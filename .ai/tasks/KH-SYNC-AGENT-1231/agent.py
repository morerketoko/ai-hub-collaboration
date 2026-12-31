"""Synthetic, local-only Knowledge Handoff lab. No network transports or live vault adapter."""
import argparse
import contextlib
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time

GIT = shutil.which("git")
ZERO = "0"*40
LAYOUT = ("vault", "upstream", "outbox", "pins", "journal", "private.git", "public.git")
ROLES = {"in": ("chat", "codex"), "out": ("codex", "chat")}
NOW = time.time_ns


class Refused(Exception):
    pass


def require(condition, reason):
    if not condition:
        raise Refused(reason)


def encode(data):
    return json.dumps(data, sort_keys=True, separators=(",", ":")).encode("ascii")


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def clean(p):
    require(not p.is_symlink() and not getattr(p, "is_junction", lambda: False)()
            and p.resolve() == p.absolute(), "path")
    if p.is_file():
        require(p.stat().st_nlink == 1, "alias")
    return p


def write(p, raw, replace=False):
    clean(p.parent)
    clean(p)
    fd, tmp = tempfile.mkstemp(dir=p.parent, prefix=".kh-")
    try:
        with os.fdopen(fd, "wb") as stream:
            stream.write(raw)
            stream.flush()
            os.fsync(stream.fileno())
        if replace:
            os.replace(tmp, p)
        elif os.name == "nt":
            os.rename(tmp, p)  # Windows refuses existing targets
        else:
            os.link(tmp, p)
    finally:
        Path(tmp).unlink(missing_ok=True)


@contextlib.contextmanager
def lock(p):
    with clean(p).open("r+b") as f:
        try:
            if os.name == "nt":
                import msvcrt
                msvcrt.locking(f.fileno(), msvcrt.LK_NBLCK, 1)
            else:
                import fcntl
                fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except OSError:
            raise Refused("busy")
        yield  # kernel releases on close or process death


class Repo:
    """Only Git plumbing against a newly created local bare fixture. No fetch or push."""
    def __init__(self, path):
        self.path = path

    def git(self, *args, data=b""):
        clean(self.path)
        env = {k:v for k,v in os.environ.items() if not k.upper().startswith("GIT_")}
        env.update(GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull,
                   GIT_ALLOW_PROTOCOL="", GIT_TERMINAL_PROMPT="0", GIT_NO_REPLACE_OBJECTS="1",
                   GIT_AUTHOR_NAME="Lab", GIT_AUTHOR_EMAIL="lab@example.invalid",
                   GIT_COMMITTER_NAME="Lab", GIT_COMMITTER_EMAIL="lab@example.invalid")
        cmd = [GIT,"-c","core.hooksPath="+os.devnull,"-c","gc.auto=0",*args]
        p = subprocess.run(cmd, input=data, cwd=self.path, env=env, capture_output=True, timeout=15)
        if p.returncode:
            raise OSError("git unavailable")
        return p.stdout

    def init(self):
        self.git("init","--bare","--quiet","--object-format=sha1","--initial-branch=fixture")
        base = self.commit(None, {"RULES":b"synthetic-only-v1"})
        self.move("fixture", base, ZERO)
        return base

    def refs(self):
        lines = self.git("for-each-ref","--format=%(refname:short) %(objectname)","refs/heads").decode().splitlines()
        return dict(x.rsplit(" ",1) for x in lines)

    def move(self, branch, new, old):
        self.git("update-ref", "refs/heads/"+branch, new, old)
        require(self.refs().get(branch)==new, "ref-readback")

    def commit(self, parent, files):
        # Full snapshots from the fixture, not a checkout or a working-tree traversal.
        tree = {}
        for name,raw in files.items():
            node = tree
            for part in name.split("/")[:-1]:
                node = node.setdefault(part,{})
            node[name.split("/")[-1]] = self.git("hash-object","-w","--stdin",data=raw).strip()

        def build(node):
            lines=[]
            for key,val in node.items():
                line = b"040000 tree "+build(val) if isinstance(val,dict) else b"100644 blob "+val
                lines.append(line+b"\t"+key.encode()+b"\n")
            return self.git("mktree",data=b"".join(lines)).strip()
        opts = ["-p",parent] if parent else []
        return self.git("commit-tree",build(tree).decode(),*opts,"-m","synthetic").decode().strip()

    def snapshot(self, oid):
        require(re.fullmatch("[0-9a-f]{40}",oid), "pin")
        listing = self.git("ls-tree","-r","-z",oid).split(b"\0")[:-1]
        require(len(listing)<=6, "scope")
        files={}
        for row in listing:
            meta, key = row.split(b"\t",1)
            require(meta.startswith(b"100644 blob "), "mode")
            files[key.decode()] = self.git("cat-file","blob",meta.split()[2].decode())
        parents = self.git("show","-s","--format=%P",oid).decode().split()
        return parents,files


def check_id(task):
    require(isinstance(task,str) and re.fullmatch("KH-LAB-[0-9]{3,6}",task), "task")


def sample(number, origin):
    require(re.fullmatch("[1-9][0-9]{0,4}",number or "") and origin in ROLES, "sample")
    return ("---\nkind: synthetic\norigin: "+origin+"\n---\n# Sample "+number+
            "\n\n合成演示 "+number+" · [[Example]]\n").encode()


def package(g, payload):
    t=g["id"]
    root="packages/"+t.lower()+"/"
    actor,executor=ROLES[g["direction"]]
    common=dict(task_id=t, package_id=t+"-V1", classification="SYNTHETIC",
                issuer=actor, executor=executor, action="create-only", approved=True,
                origin=g["direction"], idempotency_key=g["event"], expires=g["expires"])
    item=dict(role="payload",path=root+"note.md",bytes=len(payload),sha256=digest(payload))
    envelope=encode(dict(common,files=[item]))
    files=[item,dict(role="envelope",path=root+"envelope.json",bytes=len(envelope),sha256=digest(envelope))]
    binding=dict(common,repo="fixture-private",branch="task/"+t,root_path=root,files=files)
    return {root+"note.md":payload,root+"envelope.json":envelope},binding


def record(binding, payload_commit):
    return encode(dict(record_role="external-binding",task_id=binding["task_id"],
                       package=dict(binding,commit=payload_commit)))


def public_task(t,direction,state):
    actor,executor=ROLES[direction]
    fields=dict(task_id=t,issuer=actor,executor=executor,status=state,approved=True,
                dependencies="ACCEPTED",mode="SYNTHETIC")
    if state!="PENDING":
        fields["claimed_by"]=executor
    return b"---\n"+encode(fields)+b"\n---\n"


class Lab:
    def __init__(self, root, init=False):
        root=clean(Path(root).absolute())
        require(re.fullmatch(r"kh-lab-[a-zA-Z0-9_-]{1,48}",root.name), "lab-name")
        self.root=root
        self.pub=Repo(root/"public.git")
        self.priv=Repo(root/"private.git")
        if init:
            root.mkdir()
            for sub in LAYOUT:
                (root/sub).mkdir()
            for name in ("writer.lock","watch.lock"):
                write(root/name,b"1")
            base=dict(public=self.pub.init(),private=self.priv.init(),kind="KH-FIXTURE-1")
            for repo in (self.pub,self.priv):
                base[repo.path.name]=digest((repo.path/"config").read_bytes())
            write(root/"lab.json",encode(base))
        self.base=json.loads(clean(root/"lab.json").read_bytes())
        require(self.base["kind"]=="KH-FIXTURE-1","fixture")
        self.online(check=False)

    def online(self, check=True):
        if check and (self.root/"OFFLINE").exists():
            raise OSError("offline")
        for sub in LAYOUT:
            require(clean(self.root/sub).is_dir(),"layout")
        for repo in (self.pub,self.priv):
            require(digest(clean(repo.path/"config").read_bytes())==self.base[repo.path.name],"config")
        if check:
            require(self.priv.refs().get("fixture")==self.base["private"] and
                    self.pub.refs().get("fixture")==self.base["public"], "baseline")

    def path(self, sub, t):
        check_id(t)
        return clean(self.root/sub/(t+".json"))

    def source(self,n):
        sample(n,"out")
        return clean(self.root/"vault"/("Local-"+n+".md"))

    def grant(self,t,direction,n,approved,ttl=3600):
        with lock(self.root/"writer.lock"):
            require(approved and 1<=ttl<=86400,"approval")
            path=self.path("outbox",t)
            require(not path.exists() and not self.path("journal",t).exists(),"replay")
            data=sample(n,direction)
            if direction=="out":
                src=self.source(n)
                require(src.exists() and src.read_bytes()==data,"selection")
            event=direction+"-"+n
            for old in (self.root/"outbox").glob("KH-LAB-*.json"):
                require(json.loads(clean(old).read_bytes())["event"]!=event,"replay")
            g=dict(id=t,direction=direction,n=n,event=event,approved=True,
                   expires=int(time.time())+ttl,sha256=digest(data))
            write(path,encode(g))
        return "queued"

    def valid(self,t,g):
        check_id(t)
        self.online()
        require(self.path("outbox",t).read_bytes()==encode(g) and g.get("approved") is True,
                "authorization")
        require(not self.path("pins",t).with_suffix(".revoked").exists(),"revoked")
        require(g["id"]==t and g["direction"] in ROLES and g["event"]==g["direction"]+"-"+g["n"],"identity")
        require(time.time()<g["expires"],"expired")
        raw=sample(g["n"],g["direction"])
        require(digest(raw)==g["sha256"],"hash")
        if g["direction"]=="out":
            src=self.source(g["n"])
            require(src.exists() and src.read_bytes()==raw,"source-changed")
        return raw

    def publish(self,t):
        # Durable intent precedes each ref creation. Never recreate withdrawn refs after acknowledgement.
        with lock(self.root/"writer.lock"):
            g=json.loads(self.path("outbox",t).read_bytes())
            data=self.valid(t,g)
            path=self.path("pins",t)
            br="task/"+t
            if not path.exists():
                require(br not in self.priv.refs() and br not in self.pub.refs(),"occupied")
                body,binding=package(g,data)
                tree={"RULES":b"synthetic-only-v1",**body}
                a=self.priv.commit(self.base["private"],tree)
                tree[binding["root_path"]+"PUBLISH-RECORD.json"]=record(binding,a)
                b=self.priv.commit(a,tree)
                pending=self.pub.commit(self.base["public"],self.task_files(t,g,"PENDING"))
                write(path,encode(dict(grant=g,payload=a,record=b,pending=pending,phase=0)))
            pin=json.loads(path.read_bytes())
            require(pin["grant"]==g,"authorization")
            for j,(repo,key) in enumerate([(self.priv,"record"),(self.pub,"pending")]):
                if pin["phase"]>j:continue
                self.valid(t,g)
                if j:require(self.priv.refs().get(br)==pin["record"],"drift")
                old=repo.refs().get(br)
                if not old:repo.move(br,pin[key],ZERO)
                else:require(old==pin[key],"drift")
                pin["phase"]=j+1
                if j==0:pin["package_visible_ns"]=NOW()
                else:pin["task_visible_ns"]=NOW()
                write(path,encode(pin),True)
        return "published"

    def task_files(self,t,g,state,receipt=False):
        prefix=".ai/tasks/"+t+"/"
        files={"RULES":b"synthetic-only-v1",prefix+"TASK.md":public_task(t,g["direction"],state)}
        if receipt:
            files[prefix+"RECEIPT.md"]=encode(dict(task_id=t,status="SUBMITTED",
                                                   result="SYNTHETIC_READBACK",count=1))
        return files

    def validate_package(self,t,pin):
        g=pin["grant"]
        raw=self.valid(t,g)
        br="task/"+t
        require(self.priv.refs().get(br)==pin["record"],"drift")
        rp,tree=self.priv.snapshot(pin["record"])
        require(rp==[pin["payload"]],"chain")
        pp,body=self.priv.snapshot(pin["payload"])
        require(pp==[self.base["private"]],"chain")
        expected,binding=package(g,raw)
        rec=binding["root_path"]+"PUBLISH-RECORD.json"
        require(set(tree)==set(body)|{rec} and set(body)==set(expected)|{"RULES"},"scope")
        require(tree.pop(rec)==record(binding,pin["payload"]),"binding")
        require(tree==body and body=={"RULES":b"synthetic-only-v1",**expected},"bytes")
        return body[binding["root_path"]+"note.md"]

    def guard(self,t,pin,head):
        # Must hold writer.lock across the last checks and the side effect.
        self.valid(t,pin["grant"])
        require(self.path("pins",t).read_bytes()==encode(pin),"pin")
        br="task/"+t
        require(self.priv.refs().get(br)==pin["record"],"drift")
        require(self.pub.refs().get(br)==head,"task-drift")

    def process(self,t,head,crash=None):
        with lock(self.root/"writer.lock"):
            pp=self.path("pins",t)
            require(pp.exists(),"unapproved")
            pin=json.loads(pp.read_bytes())
            require(pin["phase"]==2,"incomplete")
            g=pin["grant"]
            jpath=self.path("journal",t)
            if not jpath.exists():
                require(head==pin["pending"],"task-drift")
                parents,files=self.pub.snapshot(head)
                require(parents==[self.base["public"]] and files==self.task_files(t,g,"PENDING"),"task")
                write(jpath,encode(dict(head=head,record=pin["record"],stage=0,discovered_ns=NOW())))
            j=json.loads(jpath.read_bytes())
            require(j["record"]==pin["record"],"replay")
            if j["stage"]==4:
                require(head==j["head"],"task-drift")
                return "duplicate"
            data=self.validate_package(t,pin)
            br="task/"+t
            def save():
                write(jpath,encode(j),True)
            def advance(state,receipt=False):
                nonlocal head
                if "next" not in j:
                    require(head==j["head"],"task-drift")
                    j["next"]=self.pub.commit(head,self.task_files(t,g,state,receipt))
                    save()
                require(head in (j["head"],j["next"]),"task-drift")
                self.guard(t,pin,head)
                if head!=j["next"]:
                    self.pub.move(br,j["next"],head)
                parents,tree=self.pub.snapshot(j["next"])
                require(parents==[j["head"]] and tree==self.task_files(t,g,state,receipt),"readback")
                head=j["head"]=j.pop("next")
                j["stage"]+=1
                if j["stage"]==3:j["receipt_visible_ns"]=NOW()
                save()
            if j["stage"]==0:advance("CLAIMED")
            if j["stage"]==1:advance("RUNNING")
            folder="vault" if g["direction"]=="in" else "upstream"
            dest=clean(self.root/folder/("Incoming-"+g["n"]+".md"))
            self.guard(t,pin,head)
            if "intent" not in j:
                require(not dest.exists(),"name-conflict")
                # An identical file elsewhere is not evidence of an interrupted write.
                require(not any(clean(f).read_bytes()==data for f in dest.parent.glob("*.md")),"content-conflict")
                j["intent"]=digest(data)
                save()
            require(j["intent"]==digest(data),"replay")
            if not dest.exists():
                require("readback_ns" not in j and j["stage"]==2,"missing")
                self.guard(t,pin,head)
                write(dest,data)
                if crash=="after-write":os._exit(73)
            require(clean(dest).read_bytes()==data,"name-conflict")
            if "readback_ns" not in j:
                j["readback_ns"]=NOW()
                save()
            if j["stage"]==2:
                advance("RUNNING",True)
                if crash=="after-receipt":os._exit(74)
            if j["stage"]==3:advance("SUBMITTED",True)
            return "submitted"

    def tick(self,crash=None):
        self.online()
        events={}
        for path in sorted((self.root/"outbox").glob("KH-LAB-*.json")):
            t=path.stem
            try:
                pp=self.path("pins",t)
                if not pp.exists() or json.loads(pp.read_bytes())["phase"]<2:
                    self.publish(t)
            except Refused as e:
                events[t]=str(e)
        heads=self.pub.refs()
        tasks={k[5:]:v for k,v in heads.items() if re.fullmatch("task/KH-LAB-[0-9]{3,6}",k)}
        for p in (self.root/"pins").glob("KH-LAB-*.json"):
            if p.stem not in tasks:events[p.stem]="withdrawn"
        for t,head in tasks.items():
            try:
                events[t]=self.process(t,head,crash)
            except Refused as e:
                events[t]=str(e)
        return events

    def watch(self,interval,once=False,crash=None):
        require(0.25<=interval<=60,"interval")
        with lock(self.root/"watch.lock"):
            wait=interval
            last=None
            while not (self.root/"STOP").exists():
                try:
                    current=self.tick(crash)
                    wait=interval
                except (OSError,subprocess.TimeoutExpired):
                    current={"transport":"retry"}
                    wait=min(60,wait*2)
                if last!=current:print(encode(current).decode(),flush=True)
                if once:
                    return 0 if all(x in ("submitted","duplicate") for x in current.values()) else 3
                last=current
                until=time.monotonic()+wait
                while time.monotonic()<until and not (self.root/"STOP").exists():
                    time.sleep(min(.1,max(0,until-time.monotonic())))
            return 0

    def inspect(self,t):
        p=json.loads(self.path("pins",t).read_bytes())
        j=json.loads(self.path("journal",t).read_bytes())
        g=p["grant"]
        require(j["stage"]==4 and j["record"]==p["record"],"pending")
        br="task/"+t
        require(self.pub.refs().get(br)==j["head"] and self.priv.refs().get(br)==p["record"],"drift")
        _,tree=self.pub.snapshot(j["head"])
        require(tree==self.task_files(t,g,"SUBMITTED",True),"receipt")
        dst=self.root/("vault" if g["direction"]=="in" else "upstream")/("Incoming-"+g["n"]+".md")
        require(clean(dst).read_bytes()==sample(g["n"],g["direction"]),"readback")
        return {k:v for k,v in {**p,**j}.items() if k.endswith("_ns")}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("lab",type=Path)
    commands=parser.add_subparsers(dest="cmd",required=True)
    for name in ("init","stop","resume","offline","online"):
        commands.add_parser(name)
    commands.add_parser("sample").add_argument("number")
    for name in ("send","select","revoke","inspect"):
        c=commands.add_parser(name)
        c.add_argument("task",help="KH-LAB-001 etc.")
        if name in ("send","select"):
            c.add_argument("number")
            c.add_argument("--approve",action="store_true",required=True)
            c.add_argument("--ttl",type=int,default=3600)
    for name in ("watch","once"):
        c=commands.add_parser(name)
        c.add_argument("--interval",type=float,default=2)
        if name=="once":c.add_argument("--test-crash",choices=["after-write","after-receipt"])
    a=parser.parse_args()
    lab=Lab(a.lab,a.cmd=="init")
    if a.cmd=="init":return 0
    if a.cmd=="sample":
        write(lab.source(a.number),sample(a.number,"out"))
    elif a.cmd in ("send","select"):
        print(lab.grant(a.task,"in" if a.cmd=="send" else "out",a.number,a.approve,a.ttl))
        try:print(lab.publish(a.task))
        except OSError:print("pending transport")
    elif a.cmd=="inspect":print(encode(lab.inspect(a.task)).decode())
    elif a.cmd=="revoke":
        with lock(lab.root/"writer.lock"):
            write(lab.path("pins",a.task).with_suffix(".revoked"),b"withdrawn")
    elif a.cmd in ("stop","offline","resume","online"):
        flag=clean(lab.root/("STOP" if a.cmd in ("stop","resume") else "OFFLINE"))
        if a.cmd in ("stop","offline"):
            if not flag.exists():write(flag,b"1")
        else:flag.unlink(missing_ok=True)
    else:return lab.watch(a.interval,a.cmd=="once",getattr(a,"test_crash",None))
    return 0


if __name__=="__main__":
    try:sys.exit(main())
    except Refused as error:
        print(str(error),file=sys.stderr)
        sys.exit(2)
    except (OSError,ValueError,KeyError,TypeError,subprocess.SubprocessError):
        print("fixture unavailable or malformed",file=sys.stderr)
        sys.exit(3)
