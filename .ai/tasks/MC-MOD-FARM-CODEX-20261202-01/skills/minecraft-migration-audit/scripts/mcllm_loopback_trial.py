import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from threading import Thread
from zipfile import ZipFile


class Fixture(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        number = len(self.server.seen) + 1
        expected = [('user','test-context'),('user','test-question-1')] if number == 1 else [('user','test-question-1'),('assistant','fixture-answer-1'),('user','test-question-2')]
        payload = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        if number > 2 or self.path != '/v1/chat/completions' or payload.get('model') != 'loopback-fixture' or [(item['role'],item['content']) for item in payload['messages']] != expected:
            self.send_error(400); return
        self.server.seen.append(number)
        reply = json.dumps(dict(id='test',object='chat.completion',created=1,model='loopback-fixture',choices=[dict(index=0,finish_reason='stop',message=dict(role='assistant',content=f'fixture-answer-{number}'))])).encode()
        self.send_response(200); self.send_header('Content-Type','application/json'); self.send_header('Content-Length',str(len(reply))); self.end_headers(); self.wfile.write(reply)


if __name__ == '__main__':
    bundle, kotlin, java, test = map(Path,sys.argv[1:])
    if bundle.name != 'mcllm-fabric-1.3.0.jar' or test.resolve().name != 'codex-mod-farm-20261202-test':
        raise ValueError('Pinned source and dedicated TEST required')
    with TemporaryDirectory(dir=test,prefix='trial-mcllm-') as temp, HTTPServer(('127.0.0.1',0),Fixture) as server:
        directory = Path(temp).resolve(); paths = [bundle.resolve()]
        with ZipFile(kotlin) as archive:
            for name in archive.namelist():
                if name.startswith('META-INF/jars/') and name.endswith('.jar'):
                    dest = directory/Path(name).name; dest.write_bytes(archive.read(name)); paths.append(dest)
        server.seen = []; worker = Thread(target=server.serve_forever,daemon=True); worker.start()
        source = Path(__file__).resolve().parents[1]/'probe/McllmLoopbackTrial.java'
        env = {key:os.environ[key] for key in ('SystemRoot','WINDIR') if key in os.environ}
        env.update(TMP=temp,TEMP=temp)
        try:
            subprocess.run([java,'-Duser.home='+temp,'-cp',os.pathsep.join(map(str,paths)),source,str(server.server_port)],cwd=temp,env=env,check=True,timeout=45)
            if server.seen != [1,2]: raise AssertionError('Missing local requests')
            print('Two loopback request histories and replies verified')
        finally:
            server.shutdown(); worker.join()
