import os,sys,time,shutil,platform
from pathlib import Path
from glob import glob
def read(path,default=''):
    try:return Path(path).read_text().strip()
    except OSError:return default
def number(path,scale=1):
    try:return float(read(path))/scale
    except ValueError:return float('nan')
def temperatures():
    result={}
    for d in glob('/sys/class/hwmon/hwmon*'):
        key=read(d+'/name')
        if key in ('nvme','coretemp','spd5118'):
            v=number(d+'/temp1_input',1000)
            if v>0:result.setdefault(key,[]).append(f'{v:.0f}°C')
    return {k:' / '.join(v) for k,v in result.items()}
def supply(kind):
    return next((d for d in glob('/sys/class/power_supply/*') if read(d+'/type')==kind), '/dev/null')
battery,adapter=supply('Battery'),supply('Mains')
dev=os.stat('/').st_dev
diskstats=f'/sys/dev/block/{os.major(dev)}:{os.minor(dev)}/stat'
model=next((line.split(':',1)[1].strip() for line in read('/proc/cpuinfo').splitlines() if line.startswith('model name')), 'CPU')
model=model.split(' Gen ')[-1].replace('(R)','').replace('(TM)','')
gpu_clock=next(iter(glob('/sys/class/drm/card*/gt_act_freq_mhz')),None)
def snapshot():
    cpus=[]
    for line in read('/proc/stat').splitlines():
        if not line.startswith('cpu'):break
        a=list(map(int,line.split()[1:9]))
        cpus.append((sum(a),a[3]+a[4],a[4]))
    net=next((l.split()[0] for l in read('/proc/net/route').splitlines() if l.split()[1]=='00000000'),'')
    counters=[number(f'/sys/class/net/{net}/statistics/{key}_bytes') for key in ('rx','tx')]
    disk=read(diskstats,'0 0 0 0 0 0 0').split()
    counters.extend(int(disk[i])*512 for i in (2,6))
    return time.monotonic(),cpus,net,counters
def rate(x):
    if not x>=0:return '—'
    return f'{x/1048576:.1f} MiB/s' if x>=1048576 else f'{x/1024:.0f} KiB/s'
def paint(color,text):return f'\033[38;2;{color}m{text}\033[0m'
blue='153;206;239';ice='148;220;217';lilac='188;190;255';white='237;246;255';grey='185;200;228'
def graph(v,n=10):
    count=round(max(0,min(100,v))*n/100)
    return paint(blue,'▰'*count)+paint('87;104;138','▱'*(n-count))
def render(old,new):
    now,cpus,net,counters=new
    dt=now-old[0]
    load=[]
    for (t,i,w),(pt,pi,pw) in zip(cpus,old[1]):
        load.append(max(0,100*(1-(i-pi)/max(1,t-pt))))
    rx,tx,rd,wr=[rate((v-u)/dt) for v,u in zip(counters,old[3])]
    if net!=old[2]:rx=tx='—'
    mem={l.split(':')[0]:int(l.split()[1])/1048576 for l in read('/proc/meminfo').splitlines()}
    b=dict(l.split('=',1) for l in read(battery+'/uevent').replace('POWER_SUPPLY_','').splitlines() if '=' in l)
    def unit(k):return float(b.get(k,'nan'))/1e6
    full,design,energy,power=map(unit,['ENERGY_FULL','ENERGY_FULL_DESIGN','ENERGY_NOW','POWER_NOW'])
    temp=temperatures()
    mhz=[number(f,1000) for f in glob('/sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq')]
    days,rem=divmod(int(float(read('/proc/uptime').split()[0])),86400)
    disk=shutil.disk_usage('/')
    lines=[]
    width=min(48,shutil.get_terminal_size().columns-1)
    def section(n,title,col):
        if lines:lines.append('')
        lines.append(paint(col,f'{n:02}   {title}  '+ '─'*(width-7-len(title))))
    def row(k,v):
        lines.append(paint(grey,k)+paint(white,str(v).rjust(width-len(k))))
    section(1,'SYSTEM',blue)
    row('Host',read('/sys/class/dmi/id/product_version'))
    row('Session','Hyprland  /  Wayland')
    row('Kernel',platform.release())
    row('Uptime',f'{days}d  {rem//3600:02}h  {rem%3600//60:02}m')
    row('Power profile',read('/sys/firmware/acpi/platform_profile'))
    row('Processes',sum(n.isdigit() for n in os.listdir('/proc')))
    row('Local time',time.strftime('%a  %d %b  %H:%M:%S'))
    section(2,'PROCESSOR',blue)
    row(model[:25],f'{load[0]:.1f}%  /  '+temp.get('coretemp','—'))
    row('Clock  avg / max',f'{sum(mhz)/max(1,len(mhz))/1000:.2f} / {max(mhz,default=0)/1000:.2f} GHz')
    row('Load  1 / 5 / 15m','  '.join(read('/proc/loadavg').split()[:3]))
    wait=100*(cpus[0][2]-old[1][0][2])/max(1,cpus[0][0]-old[1][0][0])
    row('I/O wait',f'{wait:.1f}%')
    half=min(6,len(load)//2)
    for a in range(1,half+1):
        def core(i):return paint(grey,f'{i-1:02} ')+graph(load[i],9)+paint(white,f'{load[i]:4.0f}%')
        lines.append(core(a)+' '*(width-34)+(core(a+half) if a+half<len(load) else ''))
    if gpu_clock:row('Intel GPU clock',read(gpu_clock,'—')+' MHz')
    section(3,'MEMORY',lilac)
    row('Used / total',f'{mem["MemTotal"]-mem["MemAvailable"]:.2f} / {mem["MemTotal"]:.2f} GiB')
    for label,key in [('Available','MemAvailable'),('Page cache','Cached'),('Buffers','Buffers'),('Shared','Shmem')]:
        row(label,f'{mem[key]:.2f} GiB')
    row('Swap',f'{mem["SwapTotal"]-mem["SwapFree"]:.2f} / {mem["SwapTotal"]:.2f} GiB')
    row('DIMM sensors',temp.get('spd5118','—'))
    pressure=read('/proc/pressure/memory').split()
    if pressure:row('Memory stalls  /  10s',pressure[1].split('=')[1]+'%')
    zram=read('/sys/block/zram0/mm_stat').split()
    if zram:row('ZRAM physical use',f'{int(zram[2])/1048576:.1f} MiB')
    section(4,'BATTERY',ice)
    if not b:
        row('Battery','Not detected')
    else:
        row('Charge',b.get('CAPACITY','—')+'%  /  '+b.get('STATUS','—'))
        row('Source','AC adapter' if read(adapter+'/online')=='1' else 'Battery')
        row('Charge mode',b.get('CHARGE_TYPES','—'))
        row('Design capacity',f'{design:.1f} Wh')
        row('Capacity lost',f'{design-full:.2f} Wh')
        row('Energy / full',f'{energy:.2f} / {full:.2f} Wh')
        row('Health',f'{100*full/(design or float("nan")):.1f}%')
        row('Cycles',b.get('CYCLE_COUNT','—'))
        row('Voltage / power',f'{unit("VOLTAGE_NOW"):.2f} V  /  {power:.1f} W')
    section(5,'STORAGE',lilac)
    row('Root filesystem',f'{disk.used/2**30:.1f} / {disk.total/2**30:.1f} GiB')
    row('Free space',f'{disk.free/2**30:.1f} GiB')
    row('Read / write',rd+'  /  '+wr)
    row('SSD temperature',temp.get('nvme','—'))
    section(6,'NETWORK',ice)
    row('Interface',net or 'Offline')
    row('Download / upload',rx+'  /  '+tx)
    if net:row('RX / TX total',f'{counters[0]/2**30:.2f} / {counters[1]/2**30:.2f} GiB')
    for link in read('/proc/net/wireless').splitlines()[2:]:
        if link.split(':')[0].strip()==net:
            row('Wi-Fi signal',link.split()[3].rstrip('.')+' dBm')
    return lines
prev=snapshot()
time.sleep(.25)
while True:
    cur=snapshot()
    lines=render(prev,cur)
    if '--test' in sys.argv:
        import re
        print(len(lines),max(len(re.sub(r'\x1b\[[0-9;]*m','',s)) for s in lines))
        break
    print('\033[?25l\033[H'+'\r\n'.join(s+'\033[K' for s in lines)+'\033[J',end='',flush=True)
    prev=cur
    time.sleep(2)
