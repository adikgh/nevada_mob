"""Симуляторға арналған жалған API: menu.json және ойдан шығарылған клиент (me.json)."""
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse


class H(BaseHTTPRequestHandler):
    def do_GET(self):
        a = parse_qs(urlparse(self.path).query).get('a', ['menu'])[0]
        self.send_response(200)
        self.send_header('Content-Type', 'application/json')
        self.end_headers()
        self.wfile.write((Path(__file__).parent / ('me.json' if a == 'me' else 'menu.json')).read_bytes())


HTTPServer(('127.0.0.1', 8399), H).serve_forever()
