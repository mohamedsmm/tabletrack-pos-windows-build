"""Local stub of the three settings routes the app writes to, to the contract in
the API inventory: GET/PUT /pos/tax-settings, GET/POST/PUT/DELETE /pos/taxes,
GET/PUT /pos/restaurant, GET/PUT /platform/receipt-settings. No auth, in-memory,
single process. Used only to prove the app's write path end to end."""
import json
from http.server import BaseHTTPRequestHandler, HTTPServer

STATE = {
    "tax_settings": {"tax_mode": "order", "tax_inclusive": False,
                     "include_charges_in_tax_base": True,
                     "taxes": [{"id": 1, "name": "VAT", "percent": 14}],
                     "service_charges": []},
    "restaurant": {"name": "Test Kitchen", "phone": "0100", "email": "t@example.com"},
    "receipt": {"show_customer_name": True, "show_table_number": True, "show_payments": True},
}
NEXT_ID = 2


def payload(kind):
    return {"data": STATE[kind]}


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def _send(self, code, body):
        raw = json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def _body(self):
        length = int(self.headers.get("Content-Length") or 0)
        return json.loads(self.rfile.read(length) or b"{}")

    def do_GET(self):
        path = self.path.split("?")[0]
        if path.endswith("/multi-pos/check"):
            return self._send(200, {"data": {"active": True}})
        if path.endswith("/auth/pin-users"):
            return self._send(200, {"data": [{"id": 1, "name": "أحمد", "branch_id": 1, "role": "manager"}]})
        if path.endswith("/auth/me"):
            return self._send(200, {"data": {"id": 1, "name": "أحمد", "email": "a@example.com"}})
        if path.endswith("/platform/permissions"):
            return self._send(200, {"data": ["Manage Settings", "Update Menu Item", "Show Staff Member"]})
        if path.endswith("/platform/config"):
            return self._send(200, {"data": {"name": "Test Kitchen", "currency": "EGP", "timezone": "Africa/Cairo"}})
        if path.endswith("/platform/license"):
            return self._send(200, {"data": {"state": "active", "pos_enabled": True, "package_name": "Growth"}})
        if path.endswith("/pos/tax-settings"):
            return self._send(200, payload("tax_settings"))
        if path.endswith("/pos/taxes"):
            return self._send(200, {"data": STATE["tax_settings"]["taxes"]})
        if path.endswith("/pos/restaurant"):
            return self._send(200, payload("restaurant"))
        if path.endswith("/platform/receipt-settings"):
            return self._send(200, payload("receipt"))
        return self._send(404, {"message": "no route"})

    def do_PUT(self):
        global NEXT_ID
        path = self.path.split("?")[0]
        body = self._body()
        if path.endswith("/pos/tax-settings"):
            for key, value in body.items():
                STATE["tax_settings"][key] = value
            return self._send(200, payload("tax_settings"))
        if path.endswith("/pos/restaurant"):
            STATE["restaurant"].update(body)
            return self._send(200, payload("restaurant"))
        if path.endswith("/platform/receipt-settings"):
            STATE["receipt"].update(body)
            return self._send(200, payload("receipt"))
        if "/pos/taxes/" in path:
            tax_id = int(path.rsplit("/", 1)[1])
            for tax in STATE["tax_settings"]["taxes"]:
                if tax["id"] == tax_id:
                    tax.update(body)
                    return self._send(200, {"data": tax})
            return self._send(404, {"message": "no tax"})
        return self._send(404, {"message": "no route"})

    def do_POST(self):
        global NEXT_ID
        path = self.path.split("?")[0]
        body = self._body()
        if path.endswith("/multi-pos/activate"):
            return self._send(200, {"data": {
                "token": "stub-machine-token", "public_id": "STUB-1",
                "restaurant_name": "Test Kitchen", "branch_name": "Main",
                "restaurant_id": 1, "branch_id": 1}})
        if path.endswith("/auth/pin-login"):
            return self._send(200, {"data": {
                "token": "stub-user-token",
                "user": {"id": 1, "name": "أحمد", "email": "a@example.com", "branch_id": 1, "role": "manager"}}})
        if path.endswith("/auth/login"):
            return self._send(200, {"data": {
                "token": "stub-user-token",
                "user": {"id": 1, "name": "أحمد", "email": "a@example.com", "branch_id": 1, "role": "manager"}}})
        if path.endswith("/pos/taxes"):
            tax = {"id": NEXT_ID, "name": body.get("tax_name", ""), "percent": body.get("tax_percent", 0)}
            NEXT_ID += 1
            STATE["tax_settings"]["taxes"].append(tax)
            return self._send(201, {"data": tax})
        return self._send(404, {"message": "no route"})

    def do_DELETE(self):
        path = self.path.split("?")[0]
        if "/pos/taxes/" in path:
            tax_id = int(path.rsplit("/", 1)[1])
            before = len(STATE["tax_settings"]["taxes"])
            STATE["tax_settings"]["taxes"] = [t for t in STATE["tax_settings"]["taxes"] if t["id"] != tax_id]
            return self._send(200, {"deleted": before - len(STATE["tax_settings"]["taxes"])})
        return self._send(404, {"message": "no route"})


if __name__ == "__main__":
    HTTPServer(("127.0.0.1", 8777), Handler).serve_forever()
