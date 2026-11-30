import json, subprocess, threading, http.client
from datetime import datetime, timezone, timedelta
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit, parse_qs
ROOT = Path(__file__).parent
DB = {"senas": [
 {"id": 1, "palabra": "Hola", "categoria": "saludos", "idioma": "LSEC", "descripcion": "Ficha ficticia para probar la interfaz.", "videoUrl": None, "duracionSegundos": None, "actualizadoEn": "2026-11-11T12:00:00Z"},
 {"id": 2, "palabra": "Gracias", "categoria": "cortesia", "idioma": "LSEC", "descripcion": None, "videoUrl": None, "duracionSegundos": None, "actualizadoEn": "2026-11-11T12:00:00Z"},
 {"id": 3, "palabra": "Adios", "categoria": "saludos", "idioma": "LSEC", "descripcion": None, "videoUrl": None, "duracionSegundos": None, "actualizadoEn": "2026-11-11T12:00:00Z"}]}
(ROOT/'db.json').write_text(json.dumps(DB, ensure_ascii=False, indent=2), encoding='utf-8')
class Handler(BaseHTTPRequestHandler):
 protocol_version = 'HTTP/1.1'
 def log_message(self, *args): pass
 def do_GET(self):
  parsed = urlsplit(self.path)
  query = parse_qs(parsed.query)
  status = 200
  if parsed.path == '/senas':
   result = DB['senas']
   if 'categoria' in query: result = [item for item in result if item['categoria'] == query['categoria'][0]]
  elif parsed.path.startswith('/senas/'):
   identifier = parsed.path.rsplit('/',1)[1]
   if not identifier.isdecimal(): status, result = 400, {'error':'id_invalido'}
   else:
    result = next((item for item in DB['senas'] if item['id']==int(identifier)), None)
    if result is None: status, result = 404, {'error':'sena_no_encontrada'}
  else: status, result = 404, {'error':'ruta_no_encontrada'}
  payload = json.dumps(result, ensure_ascii=False, separators=(',',':')).encode()
  self.send_response(status)
  self.send_header('Content-Type','application/json; charset=utf-8')
  self.send_header('Content-Length',str(len(payload)))
  self.end_headers()
  self.wfile.write(payload)
server = ThreadingHTTPServer(('127.0.0.1',8765),Handler)
threading.Thread(target=server.serve_forever,daemon=True).start()
results=[]
for route in ['/senas','/senas/1','/senas?categoria=saludos','/senas/999','/senas/abc','/senas?categoria=inexistente']:
 connection = http.client.HTTPConnection('127.0.0.1',8765,timeout=10)
 connection.request('GET',route,headers={'Accept':'application/json'})
 response = connection.getresponse()
 raw = f'HTTP/1.1 {response.status} {response.reason}\n' + '\n'.join(f'{k}: {v}' for k,v in response.getheaders()) + '\n\n' + response.read().decode()
 results.append({'route':route,'timestamp':datetime.now(timezone(timedelta(hours=-5))).isoformat(timespec='seconds'),'exit_code':0,'response':raw,'stderr':''})
 connection.close()
server.shutdown()
capture=subprocess.run(['curl.exe','-i','--max-time','10','-w','\nHTTP_CODE=%{http_code}\n','https://my-json-server.typicode.com/typicode/demo/posts/1'],capture_output=True,encoding='utf-8')
results.append({'route':'public_demo','timestamp':datetime.now(timezone(timedelta(hours=-5))).isoformat(timespec='seconds'),'exit_code':capture.returncode,'response':capture.stdout,'stderr':capture.stderr})
(ROOT/'evidence.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(results,ensure_ascii=False,indent=2))
