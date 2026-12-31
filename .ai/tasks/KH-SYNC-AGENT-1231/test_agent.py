"""Run with python -B test_agent.py. Only creates disposable, synthetic local fixtures."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import time

from agent import Lab, clean, sample, encode, write, record, package, public_task, Refused, ZERO

HERE=Path(__file__).resolve().parent
TASK="KH-LAB-001"
BR="task/"+TASK
events=[]
timing={}


def expect(test, label):
    if not test:raise AssertionError(label)
    events.append(label)
    print("PASS",label,flush=True)


def cmd(lab,*args):
    return [sys.executable,"-B",str(HERE/"agent.py"),str(lab.root),*args]


def run(lab,*args,code=0):
    p=subprocess.run(cmd(lab,*args),capture_output=True,timeout=70)
    if p.returncode!=code:
        raise AssertionError((args,p.returncode,p.stdout[:120],p.stderr[:160]))
    return p.stdout.decode().strip()


def wait_until(condition,timeout=60):
    limit=time.monotonic()+timeout
    while not condition():
        if time.monotonic()>limit:raise AssertionError("timeout")
        time.sleep(.08)


def finished(lab,t):
    path=lab.path("journal",t)
    return path.exists() and json.loads(path.read_bytes())["stage"]==4


def report(lab,t,key):
    times=json.loads(run(lab,"inspect",t))
    names=["package_visible_ns","task_visible_ns","discovered_ns","readback_ns","receipt_visible_ns"]
    raw=[times[n] for n in names]
    expect(sorted(raw)==raw and raw[-1]>raw[0],key+" timestamp order")
    timing[key]={**times,"publish_to_discovery_ms":round((raw[2]-raw[0])/1e6,3),
                 "discovery_to_readback_ms":round((raw[3]-raw[2])/1e6,3),
                 "readback_to_receipt_ms":round((raw[4]-raw[3])/1e6,3),
                 "total_ms":round((raw[-1]-raw[0])/1e6,3)}


def unique(lab,t,folder,n,origin):
    key=".ai/tasks/"+t+"/RECEIPT.md"
    history=lab.pub.git("log","--format=%H","task/"+t,"--",key).splitlines()
    files=list((lab.root/folder).glob("*.md"))
    return len(history)==len(files)==1 and files[0].read_bytes()==sample(n,origin)


def main(base):
    seed=base/"kh-lab-template"
    subprocess.run([sys.executable,"-B",str(HERE/"agent.py"),str(seed),"init"],check=True,timeout=25)
    def copy(name,source=seed):
        return Lab(shutil.copytree(source,base/("kh-lab-"+name)))
    worker=copy("loop")
    run(worker,"sample","7")
    run(worker,"select",TASK,"7",code=2)
    expect(not list((worker.root/"outbox").iterdir()) and BR not in worker.priv.refs(),"no implicit export")
    run(worker,"offline")
    watch=subprocess.Popen(cmd(worker,"watch","--interval","0.3"),stdout=subprocess.PIPE,stderr=subprocess.PIPE)
    try:
        wait_until(lambda:watch.poll() is None)
        time.sleep(.65)
        run(worker,"once",code=2)
        expect(watch.poll() is None,"watch lock excludes second instance")
        run(worker,"send",TASK,"1","--approve")
        expect(BR not in worker.pub.refs() and not list((worker.root/"vault").glob("Incoming*")),"offline queue only")
        run(worker,"online")
        wait_until(lambda:finished(worker,TASK))
        report(worker,TASK,"inbound")
        expect((worker.root/"vault/Incoming-1.md").read_bytes()==sample("1","in"),"local note byte readback")
        expect(len(list((worker.root/"outbox").glob("*.json")))==1,"import never auto exported")
        t2="KH-LAB-002"
        run(worker,"select",t2,"1","--approve",code=2)
        expect("task/"+t2 not in worker.priv.refs(),"import not eligible as local selection")
        run(worker,"select",t2,"7","--approve")
        wait_until(lambda:finished(worker,t2))
        report(worker,t2,"outbound")
        expect(unique(worker,t2,"upstream","7","out"),"selected note and single upstream receipt")
        for t in [TASK,t2]:
            _,files=worker.pub.snapshot(worker.pub.refs()["task/"+t])
            expect(not any(b"Sample" in v or b"sha256" in v or b"packages/" in v for v in files.values()),
                   "minimal public projection "+t)
    finally:
        run(worker,"stop")
        watch.wait(timeout=45)
    expect(watch.returncode==0,"cooperative stop")
    run(worker,"resume")
    expect(set(json.loads(run(worker,"once")).values())=={"duplicate"},"restart durable deduplication")
    run(worker,"send","KH-LAB-003","1","--approve",code=2)
    expect("task/KH-LAB-003" not in worker.pub.refs(),"event replay under another task")
    ready=copy("ready")
    run(ready,"send",TASK,"2","--approve")
    for stage,status in [("after-write",73),("after-receipt",74)]:
        w=copy(stage,ready.root)
        run(w,"once","--test-crash",stage,code=status)
        p=w.root/"vault/Incoming-2.md"
        before=(p.stat().st_ino,p.stat().st_mtime_ns)
        _,tree=w.pub.snapshot(w.pub.refs()[BR])
        expect(p.read_bytes()==sample("2","in") and any(k.endswith("RECEIPT.md") for k in tree)==(status==74),
               stage+" interrupted at boundary")
        run(w,"once")
        run(w,"once")
        expect(unique(w,TASK,"vault","2","in") and before==(p.stat().st_ino,p.stat().st_mtime_ns),
               stage+" recovery no second write")
        report(w,TASK,stage)
    w=copy("different",ready.root)
    (w.root/"vault/Incoming-2.md").write_bytes(b"existing")
    expect("name-conflict" in run(w,"once",code=3) and (w.root/"vault/Incoming-2.md").read_bytes()==b"existing","preserve conflicting note")
    w=copy("source")
    run(w,"sample","3")
    run(w,"select",TASK,"3","--approve")
    (w.root/"vault/Local-3.md").write_bytes(b"changed")
    expect("source-changed" in run(w,"once",code=3) and not list((w.root/"upstream").iterdir()),"selection drift")
    w=copy("blocked",ready.root)
    run(w,"revoke",TASK)
    expect("revoked" in run(w,"once",code=3) and not list((w.root/"vault").iterdir()),"withdraw approval")
    for case in ["missing","expired","wrong-executor","unapproved","moved","chain","hash","count","path","extra","foreign","withdrawn","public-drift","dependency","content"]:
        w=copy(case,ready.root)
        pp=w.path("pins",TASK)
        pin=json.loads(pp.read_bytes())
        grant=pin["grant"]
        prefix="packages/"+TASK.lower()+"/"
        if case=="missing":
            pp.unlink()
        elif case=="expired":
            grant["expires"]=1
            write(w.path("outbox",TASK),encode(grant),True)
        elif case=="unapproved":
            grant["approved"]=False
            write(w.path("outbox",TASK),encode(grant),True)
        elif case=="withdrawn":
            w.priv.git("update-ref","-d","refs/heads/"+BR,pin["record"])
        elif case in ("wrong-executor","dependency","public-drift"):
            _,files=w.pub.snapshot(pin["pending"])
            key=".ai/tasks/"+TASK+"/TASK.md"
            if case=="wrong-executor":files[key]=files[key].replace(b"codex",b"other")
            if case=="dependency":files[key]=files[key].replace(b"ACCEPTED",b"BLOCKED")
            new=w.pub.commit(w.base["public"],files)
            if case=="public-drift":new=w.pub.commit(pin["pending"],files)
            w.pub.move(BR,new,pin["pending"])
            if case!="public-drift":pin["pending"]=new
        else:
            _,tree=w.priv.snapshot(pin["record"])
            key=prefix+"PUBLISH-RECORD.json"
            rec=json.loads(tree[key])
            item=rec["package"]["files"][0]
            if case=="hash":item["sha256"]="0"*64
            if case=="count":item["bytes"]+=1
            if case=="path":item["path"]="../unsafe.md"
            if case=="foreign":rec["package"]["repo"]="foreign"
            if case=="extra":tree["other.md"]=b"extra"
            if case=="content":tree[prefix+"note.md"]=b"changed"
            tree[key]=encode(rec)
            new=w.priv.commit(w.base["private"] if case=="chain" else pin["payload"],tree)
            if case=="moved":new=w.priv.commit(pin["record"],tree)
            w.priv.move(BR,new,pin["record"])
            if case!="moved":pin["record"]=new
        if case!="missing":write(pp,encode(pin),True)
        rejected=run(w,"once",code=3)
        expect(TASK in rejected and not list((w.root/"vault").iterdir()) and not (w.root/"unsafe.md").exists(),
               "reject "+case)
    return {"transport":"local Git synthetic only","interval_seconds":0.3,
            "passed":len(events),"cases":events,"clock":"unix nanoseconds","measurements":timing}


if __name__=="__main__":
    with tempfile.TemporaryDirectory(dir=HERE,prefix="trial-") as tmp:
        output=main(Path(tmp))
    print(json.dumps(output["measurements"],indent=2))
    if "--save" in sys.argv:
        (HERE/"results.json").write_text(json.dumps(output,indent=2)+"\n",encoding="utf-8")
