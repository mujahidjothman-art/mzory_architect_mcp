"""The user's own .skp library: index, search in Arabic and English, and insert through the real chain."""
import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import threading
import time
import unittest

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "mcp_server"))
SERVER = os.path.join(ROOT, "mcp_server", "sketchup_mcp_server.py")
FAKE = os.path.join(ROOT, "tests", "ruby", "fake_sketchup_server.rb")


def skp_bytes(version="22.0.354", body=b""):
    """The start of a real .skp: 'SketchUp Model' and the version in UTF-16."""
    return b"\xff\xfe\xff\x0e" + "SketchUp Model".encode("utf-16-le") + b"\xff\xfe\xff\x0b" + \
        ("{%s}" % version).encode("utf-16-le") + body


def make_library(root):
    files = {
        "01_Living/Sofas/ModernSofa_3seat.skp": skp_bytes(body=b"a" * 10),
        "01_Living/Sofas/قنفة كلاسيك.skp": skp_bytes("24.0.484", b"b" * 10),
        "01_Living/Tables/coffee table oak.skp": skp_bytes(body=b"c" * 10),
        "02_Bedroom/سرير مزدوج.skp": skp_bytes(body=b"d" * 10),
        "02_Bedroom/كنتور 4 أبواب.skp": skp_bytes(body=b"e" * 10),
        "08_Telegram/copy/ModernSofa_3seat.skp": skp_bytes(body=b"a" * 10),  # the same model again
        "08_Telegram/ثريا كريستال.skp": b"not a real header",
        "08_Telegram/readme.txt": b"x",
        "08_Telegram/ModernSofa_3seat~.skp": b"backup",
    }
    for rel, data in files.items():
        p = os.path.join(root, *rel.split("/"))
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "wb") as f:
            f.write(data)


class LibraryIndexTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.root = os.path.join(self.tmp, "SketchUp_Library")
        make_library(self.root)
        os.environ["SKETCHUP_MCP_LIBRARY_HOME"] = os.path.join(self.tmp, "home")
        import importlib

        import library
        self.L = importlib.reload(library)

    def tearDown(self):
        os.environ.pop("SKETCHUP_MCP_LIBRARY_HOME", None)
        shutil.rmtree(self.tmp, ignore_errors=True)

    def test_index_counts_versions_and_duplicates_without_touching_the_library(self):
        before = sorted(os.listdir(self.root))
        s = self.L.index({"root": self.root})
        self.assertEqual(7, s["models"])  # readme and the ~ backup are skipped
        self.assertEqual(6, s["unique_models"])
        self.assertEqual(1, s["duplicate_copies"])
        self.assertEqual(1, s["saved_in_newer_sketchup"])
        self.assertEqual(1, s["version_unknown"])
        self.assertEqual({"01_Living": 3, "02_Bedroom": 2, "08_Telegram": 2}, s["categories"])
        self.assertEqual(before, sorted(os.listdir(self.root)))
        self.assertTrue(s["index_file"].startswith(os.path.join(self.tmp, "home")))
        again = self.L.index({"root": self.root})
        self.assertEqual(0, again["files_read"])
        self.assertEqual(7, again["files_unchanged"])

    def test_search_in_arabic_iraqi_and_english(self):
        self.L.index({"root": self.root})
        names = lambda q, **kw: [r["name"] for r in self.L.search(dict(kw, query=q))["results"]]  # noqa: E731
        sofas = names("كنبة")
        self.assertEqual({"ModernSofa_3seat", "قنفة كلاسيك"}, set(sofas))
        self.assertEqual(set(sofas), set(names("sofas")))
        self.assertEqual(["ModernSofa_3seat"], names("كنبة", include_newer=False))
        self.assertEqual(["كنتور 4 أبواب"], names("wardrobe"))
        self.assertEqual("سرير مزدوج", names("double bed")[0])  # the wardrobe follows: it is in the Bedroom folder
        self.assertIn("coffee table oak", names("طاولة قهوة"))
        self.assertEqual(["ثريا كريستال"], names("الثريات"))
        r = self.L.search({"query": "modern sofa"})
        top = r["results"][0]
        self.assertEqual("ModernSofa_3seat", top["name"])
        self.assertEqual(2, top["copies"])
        self.assertTrue(os.path.isfile(top["path"]))
        self.assertEqual(["سرير مزدوج", "كنتور 4 أبواب"], sorted(names("", category="bedroom")))

    def test_clear_messages(self):
        with self.assertRaises(self.L.LibraryError):
            self.L.search({"query": "sofa"})  # nothing indexed yet
        with self.assertRaises(self.L.LibraryError):
            self.L.index({"root": os.path.join(self.tmp, "nope")})
        self.assertEqual("22.0.354", self.L.skp_version(os.path.join(self.root, "02_Bedroom", "سرير مزدوج.skp")))


def free_port():
    s = socket.socket()
    s.bind(("127.0.0.1", 0))
    p = s.getsockname()[1]
    s.close()
    return p


@unittest.skipUnless(shutil.which("ruby"), "ruby is needed for the fake SketchUp")
class LibraryEndToEndTest(unittest.TestCase):
    def test_index_search_preview_insert(self):
        tmp = tempfile.mkdtemp()
        root = os.path.join(tmp, "lib")
        make_library(root)
        port = free_port()
        fake = subprocess.Popen(["ruby", FAKE, str(port)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        try:
            line, deadline = "", time.time() + 20
            while "READY" not in line and time.time() < deadline:
                line = fake.stdout.readline()
            self.assertIn("READY", line)
            threading.Thread(target=lambda: [None for _ in fake.stdout], daemon=True).start()
            env = dict(os.environ, SKETCHUP_MCP_PORT=str(port), SKETCHUP_MCP_LIBRARY_HOME=os.path.join(tmp, "home"))
            mcp = subprocess.Popen([sys.executable, SERVER], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                   stderr=subprocess.PIPE, env=env)
            n = [0]

            def call(name, args):
                n[0] += 1
                mcp.stdin.write((json.dumps({"jsonrpc": "2.0", "id": n[0], "method": "tools/call",
                                             "params": {"name": name, "arguments": args}}) + "\n").encode())
                mcp.stdin.flush()
                return json.loads(mcp.stdout.readline())["result"]

            r = call("library_index", {"root": root})
            self.assertFalse(r["isError"], r)
            r = call("library_search", {"query": "سرير"})
            path = json.loads(r["content"][-1]["text"])["results"][0]["path"]
            r = call("library_preview", {"path": path})
            self.assertFalse(r["isError"], r)
            self.assertEqual("image", r["content"][0]["type"])
            r = call("library_insert", {"path": path, "origin": [2000, 1500, 0], "rotation": 90, "fit_mm": [None, None, 1000]})
            self.assertFalse(r["isError"], r)
            res = json.loads(r["content"][-1]["text"])
            self.assertEqual("I03-Furniture", res["created"][0]["tag"])
            self.assertAlmostEqual(1.25, res["scale"], places=3)
            newer = [p for p in json.loads(call("library_search", {"query": "قنفة"})["content"][-1]["text"])["results"]
                     if p["sketchup_version"] == "24.0.484"][0]["path"]
            res = json.loads(call("library_insert", {"path": newer})["content"][-1]["text"])
            self.assertTrue(any("allow_newer" in w for w in res["warnings"]), res)
            r = call("library_insert", {"path": os.path.join(root, "08_Telegram", "readme.txt")})
            self.assertTrue(r["isError"])
            mcp.stdin.close()
            mcp.wait(timeout=10)
        finally:
            fake.terminate()
            fake.wait(timeout=10)
            shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    unittest.main()
