"""The stdio server survives bad messages, and every skill has front matter that Claude can load."""
import glob
import json
import os
import re
import subprocess
import sys
import unittest

import yaml

ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
sys.path.insert(0, os.path.join(ROOT, "mcp_server"))
import sketchup_mcp_server as server  # noqa: E402

SERVER = os.path.join(ROOT, "mcp_server", "sketchup_mcp_server.py")


class ProtocolTest(unittest.TestCase):
    def talk(self, *lines):
        out = subprocess.run([sys.executable, "-I", SERVER], input="\n".join(lines) + "\n", capture_output=True,
                             text=True, encoding="utf-8", timeout=30)
        self.assertEqual(0, out.returncode, out.stderr)
        return [json.loads(x) for x in out.stdout.splitlines()]

    def test_bad_messages_get_an_error_and_the_server_keeps_running(self):
        replies = self.talk("[1]", "[]", '"ping"', '{"jsonrpc":"2.0","id":1,"method":"ping","params":5}',
                            '{"jsonrpc":"2.0","id":2,"method":"ping"}')
        self.assertEqual(-32600, replies[0][0]["error"]["code"])
        self.assertEqual(-32600, replies[1]["error"]["code"])
        self.assertEqual(-32600, replies[2]["error"]["code"])
        self.assertEqual({"jsonrpc": "2.0", "id": 1, "result": {}}, replies[3])
        self.assertEqual({"jsonrpc": "2.0", "id": 2, "result": {}}, replies[4])

    def test_quoted_front_matter_values(self):
        meta = server._parse_front_matter('---\nname: a\ndescription: "say \\"hi\\": now"\nx: \'it\'\'s\'\n---\n')
        self.assertEqual({"name": "a", "description": 'say "hi": now', "x": "it's"}, meta)


class SkillFilesTest(unittest.TestCase):
    """Claude Code reads SKILL.md front matter as YAML; a bad one is skipped or loses its description."""

    def test_every_skill_has_valid_front_matter(self):
        listed = {s["folder"]: s for s in server.list_skills()}
        paths = sorted(glob.glob(os.path.join(ROOT, "skills", "*", "SKILL.md")))
        self.assertTrue(paths)
        for path in paths:
            folder = os.path.basename(os.path.dirname(path))
            with open(path, encoding="utf-8") as f:
                m = re.match(r"^---\n(.*?)\n---\n", f.read(), re.S)
            self.assertIsNotNone(m, folder)
            try:
                meta = yaml.safe_load(m.group(1))
            except yaml.YAMLError as e:
                self.fail("%s: front matter is not valid YAML (quote the description): %s" % (folder, e))
            self.assertEqual(folder, meta.get("name"), folder)
            self.assertRegex(folder, r"^[a-z0-9-]{1,64}$")
            desc = meta.get("description")
            self.assertTrue(isinstance(desc, str) and desc.strip(), folder)
            self.assertLessEqual(len(desc), 1024, "%s: description is %d characters (limit 1024)" % (folder, len(desc)))
            self.assertEqual(desc, listed[folder]["description"], "the MCP server reads it the same way: " + folder)


if __name__ == "__main__":
    unittest.main()
