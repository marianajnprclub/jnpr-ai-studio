# Servidor local que recibe los archivos del plugin «Pattern exporter». Uso: python3 server_patrones.py
# Solo escucha en 127.0.0.1, solo acepta el origen del plugin de Figma, archivos .svg/.json/.png y hasta 50 MB por archivo.
import http.server, urllib.parse, os
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'output')
ORIGENES = ('null', 'https://www.figma.com')
EXT = ('.svg', '.json', '.png')
MAX = 50 * 1024 * 1024
class H(http.server.BaseHTTPRequestHandler):
    def cors(self):
        o = self.headers.get('Origin', 'null')
        if o in ORIGENES: self.send_header('Access-Control-Allow-Origin', o)
        self.send_header('Access-Control-Allow-Methods', 'POST, OPTIONS'); self.send_header('Access-Control-Allow-Headers', 'Content-Type')
    def do_OPTIONS(self): self.send_response(204); self.cors(); self.end_headers()
    def no(self, code): self.send_response(code); self.cors(); self.end_headers()
    def do_POST(self):
        if self.headers.get('Origin', 'null') not in ORIGENES: return self.no(403)
        n = int(self.headers.get('Content-Length', 0))
        if n <= 0 or n > MAX: return self.no(413)
        rel = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query).get('path', ['x'])[0]
        rel = '/'.join(p for p in rel.split('/') if p not in ('', '.', '..'))
        if not rel.lower().endswith(EXT): return self.no(415)
        out = os.path.join(D, rel); os.makedirs(os.path.dirname(out), exist_ok=True)
        open(out, 'wb').write(self.rfile.read(n))
        print('guardado', rel, flush=True)
        self.send_response(200); self.cors(); self.end_headers(); self.wfile.write(b'ok')
    def log_message(self, *a): pass
print('Esperando archivos en', D, flush=True)
http.server.HTTPServer(('127.0.0.1', 8766), H).serve_forever()
