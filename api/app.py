
import json
import os
import hmac
from pathlib import Path
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import psycopg


DB = {
    "host": os.environ["DB_HOST"],
    "port": os.environ["DB_PORT"],
    "dbname": os.environ["DB_NAME"],
    "user": os.environ["DB_USER"],
    "password": Path(os.environ["DB_PASSWORD_FILE"]).read_text().strip(),
    "connect_timeout": 3
}

TOKEN = Path(os.environ["API_TOKEN_FILE"]).read_text().strip()


class APIHandler(BaseHTTPRequestHandler):

    def send_json(self, status, data):
        body = json.dumps(data).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        try:
            with psycopg.connect(**DB) as conn:

                if self.path == "/api/health":
                    conn.execute("SELECT 1")
                    self.send_json(200, {"status": "ok", "db": "ok"})

                elif self.path == "/api/tickets":
                    tickets = conn.execute(
                        """
                        SELECT id, titel, beschreibung, status, erstellt_am
                        FROM tickets
                        ORDER BY id
                        """
                    ).fetchall()

                    result = []
                    for ticket in tickets:
                        result.append({
                            "id": ticket[0],
                            "titel": ticket[1],
                            "beschreibung": ticket[2],
                            "status": ticket[3],
                            "erstellt_am": ticket[4].isoformat()
                        })

                    self.send_json(200, result)

                else:
                    self.send_json(404, {"error": "not found"})

        except psycopg.Error:
            if self.path == "/api/health":
                self.send_json(503, {"status": "error", "db": "unreachable"})
            else:
                self.send_json(503, {"error": "database unavailable"})

    def do_POST(self):
        if self.path != "/api/tickets":
            self.send_json(404, {"error": "not found"})
            return

        authorization = self.headers.get("Authorization", "")

        if not hmac.compare_digest(authorization, "Bearer " + TOKEN):
            self.send_json(401, {"error": "unauthorized"})
            return

        try:
            length = int(self.headers.get("Content-Length", "0"))
            data = json.loads(self.rfile.read(length))

            if not isinstance(data, dict):
                raise ValueError()

            titel = data.get("titel")
            beschreibung = data.get("beschreibung", "")

            if not isinstance(titel, str) or not titel.strip():
                self.send_json(400, {"error": "titel is required"})
                return

            if len(titel.strip()) > 200:
                self.send_json(400, {"error": "titel too long"})
                return

            if not isinstance(beschreibung, str):
                self.send_json(400, {"error": "invalid beschreibung"})
                return

        except (ValueError, TypeError, json.JSONDecodeError):
            self.send_json(400, {"error": "invalid request body"})
            return

        try:
            with psycopg.connect(**DB) as conn:
                ticket = conn.execute(
                    """
                    INSERT INTO tickets (titel, beschreibung)
                    VALUES (%s, %s)
                    RETURNING id, titel, beschreibung, status, erstellt_am
                    """,
                    (titel.strip(), beschreibung)
                ).fetchone()

            self.send_json(201, {
                "id": ticket[0],
                "titel": ticket[1],
                "beschreibung": ticket[2],
                "status": ticket[3],
                "erstellt_am": ticket[4].isoformat()
            })

        except psycopg.Error:
            self.send_json(503, {"error": "database unavailable"})


server = ThreadingHTTPServer(("0.0.0.0", 8000), APIHandler)
server.serve_forever()
