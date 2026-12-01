"""Run a local ABBA heap comparison on copies of the stopped synthetic hopper fixture."""
import argparse
import hashlib
from pathlib import Path
import queue
import re
import shutil
import statistics
import subprocess
import threading
import time


def run(java, root, world):
    flags=['-Xms768M','-Xmx768M','-XX:+UseG1GC','-XX:ActiveProcessorCount=4','-XX:G1PeriodicGCInterval=1800','-XX:-G1PeriodicGCInvokesConcurrent','-Xlog:gc,class+load=info','-Dhttp.proxyHost=127.0.0.1','-Dhttp.proxyPort=9','-Dhttps.proxyHost=127.0.0.1','-Dhttps.proxyPort=9']
    proc=subprocess.Popen([str(java),*flags,'@libraries/net/neoforged/neoforge/21.1.267/win_args.txt','--nogui','--world',world.name],cwd=root,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,encoding='utf8',errors='replace')
    events=queue.Queue()
    def read():
        for line in proc.stdout:
            if '[class,load]' in line and 'malte0811.ferritecore.' not in line:
                continue
            events.put(line)
        events.put(None)
    threading.Thread(target=read,daemon=True).start()
    loaded=set()
    def next_line(deadline):
        line=events.get(timeout=max(.01,deadline-time.monotonic()))
        if line is None:
            raise RuntimeError('TEST server exited early')
        hit=re.search(r'\[class,load\]\s+(malte0811\.ferritecore\.[\w.$]+)',line)
        if hit:loaded.add(hit[1])
        return line
    def wait(text,seconds):
        deadline=time.monotonic()+seconds
        while time.monotonic()<deadline:
            if text in next_line(deadline):return
        raise TimeoutError(text)
    def cmd(text):
        proc.stdin.write(text+'\n');proc.stdin.flush()
    try:
        wait('Done (',180);cmd('forceload add 1 1');time.sleep(2)
        cmd('tick freeze');cmd('gamerule randomTickSpeed 0');cmd('gamerule doMobSpawning false')
        cmd('execute if data block 1 219 1 Items[{Slot:0b,id:"minecraft:paper",count:13}] unless items block 1 220 1 container.* * run say ab_initial_confirmed')
        wait('ab_initial_confirmed',15);cmd('item replace block 1 220 1 container.0 with minecraft:paper 13');cmd('tick step 160');time.sleep(9)
        cmd('execute if data block 1 219 1 Items[{Slot:0b,id:"minecraft:paper",count:26}] unless items block 1 220 1 container.* * run say ab_workload_done')
        wait('ab_workload_done',15)
        readings=[];deadline=time.monotonic()+45
        while len(readings)<5 and time.monotonic()<deadline:
            hit=re.search(r'Pause Full \(G1 Periodic Collection\).*?\d+M->(\d+)M\(',next_line(deadline))
            if hit:readings.append(int(hit[1]))
        if len(readings)!=5:raise ValueError('Insufficient post-workload full-GC observations')
        cmd('save-all flush');wait('Saved the game',30)
    finally:
        if proc.poll() is None:cmd('stop');proc.wait(timeout=90)
    if proc.returncode!=0:raise RuntimeError('Unclean server exit')
    return readings,loaded


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    for field in ('java','root','jar'):parser.add_argument(field,type=Path)
    args=parser.parse_args();root=args.root.resolve();base=root/'world-local-profile';jar=args.jar.resolve();mod=root/'mods'/jar.name
    worlds=[root/f'world-ferrite-abba-{index}' for index in range(1,5)]
    if root.name!='server-spark-local-proof' or not (base/'level.dat').is_file() or not jar.name.startswith('ferritecore-') or mod.exists() or any(w.exists() for w in worlds):raise ValueError('Fresh isolated benchmark required')
    fingerprint=hashlib.sha256(jar.read_bytes()).digest();medians={False:[],True:[]}
    for world,enabled in zip(worlds,(False,True,True,False)):
        shutil.copytree(base,world)
        if enabled:shutil.copyfile(jar,mod)
        try:readings,loaded=run(args.java.resolve(),root,world)
        finally:
            if enabled and mod.exists() and hashlib.sha256(mod.read_bytes()).digest()==fingerprint:mod.unlink()
        if bool(loaded)!=enabled:raise ValueError('Runtime class-loading mismatch')
        medians[enabled].append(statistics.median(readings))
        print('enabled',enabled,'classes',len(loaded),'post-GC MiB',readings,'median',medians[enabled][-1],flush=True)
    print('ABBA run medians',medians,flush=True)
