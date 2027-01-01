"""Watch one submitted Codex prompt in a normal-screen tmux pane."""
import re
import subprocess
import sys
import time


def tmux(*args):
    return subprocess.check_output(['tmux', *args], text=True).removesuffix('\n')


def watch(pane, token):
    target = ['-t', pane]
    fmt = '#{pane_current_command} #{pane_in_mode} #{alternate_on} #{@codex_read_id} #{pane_height}'
    prompt = None
    for tick in range(2400):
        time.sleep(.25)
        state = tmux('display-message', '-p', *target, fmt)
        if not state.startswith(f'codex 0 0 {token} '):
            return
        height = int(state.split()[-1])
        rows = tmux('capture-pane', '-p', *target, '-S', '-500').split('\n')
        # capture-pane includes empty bottom rows. Preserve them for line offsets.
        marks = [i for i, row in enumerate(rows) if row == '›' or row.startswith('› ')]
        if len(marks) < 2:
            if tick > 40 and prompt is None:
                return
            continue
        question, composer = marks[-2:]
        if prompt is None:
            if question < len(rows) - height:
                if tick > 40:
                    return
                continue
            prompt = rows[question]
        if rows[question] != prompt:
            return
        if question >= len(rows) - height:
            continue
        for i in range(question + 1, composer):
            match = re.match(r'^•\s+(?:#+\s+)?(?=\S)', rows[i])
            if match:
                jump = ['copy-mode', *target]
                for command in (['history-bottom'], ['-N', str(len(rows) - i - 1), 'cursor-up'], ['scroll-top'],
                                ['start-of-line'], ['-N', str(match.end()), 'cursor-right']):
                    jump.extend([';', 'send-keys', *target, '-X', *command])
                tmux(*jump)
                return


if __name__ == '__main__':
    try:
        watch(*sys.argv[1:])
    except subprocess.CalledProcessError:
        pass  # Pane closed.
