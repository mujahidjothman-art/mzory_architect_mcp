"""End-to-end test: MCP client -> Python MCP server -> TCP -> Ruby extension (on the mock API).

Run:  python -m unittest discover -s tests/python -v
Needs: Python 3.8+ and Ruby (any recent version) on PATH.
"""
import json
import os
import shutil
import socket
import subprocess
import sys
import time
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SERVER = os.path.join(ROOT, "mcp_server", "sketchup_mcp_server.py")
FAKE = os.path.join(ROOT, "tests", "ruby", "fake_sketchup_server.rb")


def free_port():
    s = socket.socket()
    s.bind(("127.0.0.1", 0))
    p = s.getsockname()[1]
    s.close()
    return p


@unittest.skipUnless(shutil.which("ruby"), "ruby is needed for the fake SketchUp")
class TestMcpEndToEnd(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.port = free_port()
        cls.fake = subprocess.Popen(["ruby", FAKE, str(cls.port)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                    text=True)
        deadline = time.time() + 20
        line = ""
        while "READY" not in line and time.time() < deadline:
            line = cls.fake.stdout.readline()
            if not line and cls.fake.poll() is not None:
                break
        assert "READY" in line, "fake SketchUp did not start: " + line
        # keep draining its log so the pipe never fills
        import threading
        threading.Thread(target=lambda: [None for _ in cls.fake.stdout], daemon=True).start()
        env = dict(os.environ, SKETCHUP_MCP_PORT=str(cls.port))
        cls.mcp = subprocess.Popen([sys.executable, SERVER], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                   stderr=subprocess.PIPE, env=env)
        cls.next_id = 0

    @classmethod
    def tearDownClass(cls):
        cls.mcp.stdin.close()
        cls.mcp.wait(timeout=10)
        cls.fake.terminate()
        cls.fake.wait(timeout=10)

    def rpc(self, method, params=None, notify=False):
        msg = {"jsonrpc": "2.0", "method": method}
        if params is not None:
            msg["params"] = params
        if not notify:
            type(self).next_id += 1
            msg["id"] = self.next_id
        self.mcp.stdin.write((json.dumps(msg) + "\n").encode())
        self.mcp.stdin.flush()
        if notify:
            return None
        line = self.mcp.stdout.readline()
        resp = json.loads(line)
        self.assertEqual(resp["id"], msg["id"])
        return resp

    def call(self, name, args=None):
        r = self.rpc("tools/call", {"name": name, "arguments": args or {}})
        return r["result"]

    def text(self, result):
        return json.loads(result["content"][-1]["text"])

    def test_01_initialize_and_list(self):
        r = self.rpc("initialize", {"protocolVersion": "2025-06-18", "capabilities": {},
                                    "clientInfo": {"name": "test", "version": "0"}})
        self.assertEqual(r["result"]["protocolVersion"], "2025-06-18")
        self.rpc("notifications/initialized", notify=True)
        tools = self.rpc("tools/list")["result"]["tools"]
        names = {t["name"] for t in tools}
        for n in ("build", "capture_view", "calculate", "read_skill", "run_ruby"):
            self.assertIn(n, names)

    def test_02_status(self):
        r = self.call("sketchup_status")
        self.assertFalse(r["isError"], r)
        self.assertTrue(self.text(r)["pong"])

    def test_03_build_and_quantities(self):
        r = self.call("build", {"builder": "generic_box",
                                "params": {"size": [2000, 1000, 500], "tag": "foundation"}})
        self.assertFalse(r["isError"], r)
        created = self.text(r)["created"]
        self.assertEqual(created[0]["bounds_mm"]["size"], [2000.0, 1000.0, 500.0])
        q = self.text(self.call("quantities", {"tag": "S01-Foundations"}))
        self.assertAlmostEqual(q["volume_by_tag_m3"]["S01-Foundations"], 1.0, places=2)

    def test_04_bad_builder_is_reported_not_crashing(self):
        r = self.call("build", {"builder": "no_such_builder"})
        self.assertTrue(r["isError"])
        self.assertIn("Unknown builder", r["content"][0]["text"])

    def test_05_capture_view_returns_image(self):
        r = self.call("capture_view", {"width": 640, "height": 360})
        self.assertFalse(r["isError"], r)
        self.assertEqual(r["content"][0]["type"], "image")

    def test_06_skills(self):
        r = self.call("list_skills")
        skills = self.text(r)["skills"]
        self.assertTrue(any(s["folder"] == "architect-workflow" for s in skills), skills)
        r = self.call("read_skill", {"name": "architect-workflow"})
        self.assertFalse(r["isError"])
        self.assertIn("name: architect-workflow", r["content"][0]["text"])
        r = self.call("read_skill", {"name": "../secrets"})
        self.assertTrue(r["isError"])

    def test_07_unknown_method(self):
        r = self.rpc("does/not/exist")
        self.assertEqual(r["error"]["code"], -32601)


class TestNoSketchUp(unittest.TestCase):
    def test_clear_message_when_sketchup_is_closed(self):
        env = dict(os.environ, SKETCHUP_MCP_PORT=str(free_port()))
        p = subprocess.run([sys.executable, SERVER, "--check"], capture_output=True, text=True, encoding="utf-8", env=env, timeout=30)
        self.assertEqual(p.returncode, 1)
        self.assertIn("Start server", p.stdout)

    def test_clear_message_when_another_program_uses_the_port(self):
        # A different SketchUp bridge on the port: it answers, but not as Architect MCP.
        import threading
        srv = socket.socket()
        srv.bind(("127.0.0.1", 0))
        srv.listen(1)
        port = srv.getsockname()[1]

        def answer():
            conn, _ = srv.accept()
            conn.recv(65536)
            conn.sendall(b'{"id":1,"ok":false,"error":"BadToken","code":"BAD_TOKEN"}\n')
            conn.close()

        t = threading.Thread(target=answer, daemon=True)
        t.start()
        try:
            env = dict(os.environ, SKETCHUP_MCP_PORT=str(port))
            p = subprocess.run([sys.executable, SERVER, "--check"], capture_output=True, text=True, encoding="utf-8", env=env,
                               timeout=30)
        finally:
            srv.close()
        self.assertEqual(p.returncode, 1)
        self.assertIn("not as Architect MCP", p.stdout)
        self.assertIn("Change port", p.stdout)


if __name__ == "__main__":
    unittest.main()
