"""A Codex statusline provider using newline-delimited MCP over stdio."""

import json
import sys


URI = "ui://sora-limits/footer"
TOOL = {
    "name": "statusline",
    "title": "Sora limits",
    "description": "Show the 5h remaining allowance, reset time and thread details in the Codex footer.",
    "inputSchema": {"type": "object", "properties": {}},
    "_meta": {
        "openai/ui": {"entrypoints": [{"type": "statusline", "resourceUri": URI}]}
    },
}


from datetime import datetime
from pathlib import Path

def render(state):
    thread = state.get("thread", {})
    limits = state.get("account", {}).get("rate_limits", [])
    windows = [w for entry in sorted(limits, key=lambda l:l.get("limit_id") != "codex")
               for w in (entry.get("primary_limit"),entry.get("secondary_limit"))
               if w and w.get("window_minutes") == 300]
    remaining, reset = "—", "—"
    if windows:
        w = windows[0]
        remaining = f"{max(0,100-w['used_percent']):.0f}% left"
        if w.get("resets_at"):
            reset = datetime.fromtimestamp(w["resets_at"]).strftime("%H:%M")
    model = thread.get("model", {})
    cwd = thread.get("workspace", {}).get("cwd","")
    home = str(Path.home())
    if cwd == home or cwd.startswith(home + "/"):
        cwd = "~" + cwd[len(home):]
    fields = [("limit",f"5h {remaining} · resets {reset}"),
              ("model"," ".join(filter(None,[model.get("display_name"),model.get("reasoning_level")]))),
              ("path",cwd),("thread",thread.get("name"))]
    children = []
    for color,value in fields:
        if value:
            children.append({"type":"text","props":{"color":"status-"+color,"maxLines":1},
                             "children":[("· " if children else "")+value]})
    return {"type":"row","props":{"gap":1,"rowGap":0,"wrap":"wrap"},"children":children}


def respond(method, params):
    if method == "initialize":
        return {
            "protocolVersion": "2025-06-18",
            "capabilities": {"tools": {}, "resources": {}},
            "serverInfo": {"name": "sora-limits", "version": "1.0"},
        }
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools": [TOOL]}
    if method == "tools/call":
        if params.get("name") != TOOL["name"]:
            raise ValueError("Unknown tool name")
        return {
            "content": [{"type": "text", "text": f"The statusline resource is {URI}."}]
        }
    if method == "resources/list":
        return {
            "resources": [
                {"name": "footer", "uri": URI, "mimeType": "application/json"}
            ]
        }
    if method == "resources/templates/list":
        return {"resourceTemplates": []}
    if method == "resources/read":
        if params.get("uri") != URI:
            raise ValueError("Unknown resource URI")
        state = params.get("_meta", {}).get("com.openai/codex-statusline-state", {})
        return {
            "contents": [
                {
                    "uri": URI,
                    "mimeType": "application/json",
                    "text": json.dumps(render(state), ensure_ascii=False),
                }
            ]
        }
    raise KeyError(method)


def main():
    for line in sys.stdin.buffer:
        reply = {"jsonrpc": "2.0", "id": None}
        try:
            request = json.loads(line)
            if not isinstance(request, dict) or not isinstance(
                request.get("method"), str
            ):
                reply["error"] = {"code": -32600, "message": "Invalid request"}
            elif "id" not in request:
                continue
            else:
                reply["id"] = request["id"]
                reply["result"] = respond(request["method"], request.get("params", {}))
        except json.JSONDecodeError:
            reply["error"] = {"code": -32700, "message": "Parse error"}
        except KeyError:
            reply["error"] = {"code": -32601, "message": "Method not found"}
        except (TypeError, ValueError, AttributeError):
            reply["error"] = {"code": -32602, "message": "Invalid parameters"}
        print(json.dumps(reply), flush=True)


if __name__ == "__main__":
    main()
