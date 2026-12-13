#!/usr/bin/env python3
"""Servidor HTTP simple en puerto 8765 para probar endpoints de señas (LSEC).
Ejecuta: python3 server_8765.py
Abre: http://127.0.0.1:8765/senas
"""
import json
from pathlib import Path
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit, parse_qs

ROOT = Path(__file__).parent
DB = {"senas": [
    {"id": 1, "palabra": "Hola", "categoria": "saludos", "idioma": "LSEC", "descripcion": "Ficha ficticia para probar la interfaz.", "videoUrl": None, "duracionSegundos": None, "actualizadoEn": "2026-11-11T12:00:00Z"},
    {"id": 2, "palabra": "Gracias", "categoria": "cortesia", "idioma": "LSEC", "descripcion": None, "videoUrl": None, "duracionSegundos": None, "actualizadoEn": "2026-11-11T12:00:00Z"},
    {"id": 3, "palabra": "Adios", "categoria": "saludos", "idioma": "LSEC", "descripcion": None, "videoUrl": None, "duracionSegundos": None, "actualizadoEn": "2026-11-11T12:00:00Z"}]}

class Handler(BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *args): pass
    def do_GET(self):
        parsed = urlsplit(self.path)
        query = parse_qs(parsed.query)
        status = 200
        if parsed.path == '/senas':
            result = DB['senas']
            if 'categoria' in query:
                result = [item for item in result if item['categoria'] == query['categoria'][0]]
        elif parsed.path.startswith('/senas/'):
            identifier = parsed.path.rsplit('/', 1)[1]
            if not identifier.isdecimal():
                status, result = 400, {'error': 'id_invalido'}
            else:
                result = next((item for item in DB['senas'] if item['id'] == int(identifier)), None)
                if result is None:
                    status, result = 404, {'error': 'sena_no_encontrada'}
        else:
            status, result = 404, {'error': 'ruta_no_encontrada'}
        payload = json.dumps(result, ensure_ascii=False, separators=(',', ':')).encode()
        self.send_response(status)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Content-Length', str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

if __name__ == '__main__':
    server = ThreadingHTTPServer(('127.0.0.1', 8765), Handler)
    print("🚀 Servidor corriendo en http://127.0.0.1:8765")
    print("   Endpoints:")
    print("   GET /senas                    -> lista todas")
    print("   GET /senas?categoria=saludos  -> filtra por categoría")
    print("   GET /senas/1                  -> una por ID")
    print("   Ctrl+C para detener")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\n🛑 Servidor detenido")
        server.shutdown()