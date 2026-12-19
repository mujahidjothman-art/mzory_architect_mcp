import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "mcp_server"))
import plugin_tools  # noqa: E402
import sketchup_mcp_server as server  # noqa: E402


class PluginToolsTest(unittest.TestCase):
    def test_tools_are_listed_with_schemas(self):
        tools = {t["name"]: t for t in server.TOOLS}
        for n in ("list_plugins", "plugin_commands", "plugin_run", "plugin_build"):
            self.assertEqual("object", tools[n]["inputSchema"]["type"])
        self.assertTrue(tools["list_plugins"]["annotations"]["readOnlyHint"])
        self.assertFalse(tools["plugin_run"]["annotations"]["readOnlyHint"])

    def test_recipe_list_matches_the_extension(self):
        rb = os.path.join(os.path.dirname(__file__), "..", "..", "extension", "mzory_architect_mcp", "core", "plugin_recipes.rb")
        with open(rb, encoding="utf-8") as f:
            text = f.read()
        for r in plugin_tools.RECIPES:
            self.assertIn("'%s' => { needs:" % r, text)
            self.assertIn("def make_%s(p)" % r, text)
        self.assertEqual(len(plugin_tools.RECIPES), text.count("=> { needs:"))

    def test_ceiling_waits_for_the_extension_window(self):
        calls = []

        def call(name, args):
            calls.append(args)
            return {"pending": True, "known": [7]} if len(calls) < 4 else {"created": {"id": 9}}

        r = plugin_tools.handle("plugin_build", {"recipe": "gypsum_ceiling", "params": {"length": 5000}}, call, wait=0)
        self.assertEqual({"created": {"id": 9}}, r)
        self.assertNotIn("known", calls[0]["params"])
        self.assertEqual([7], calls[1]["params"]["known"])
        with self.assertRaises(RuntimeError):
            plugin_tools.handle("plugin_build", {"recipe": "gypsum_ceiling", "params": {}}, lambda n, a: {"pending": True}, wait=0, tries=2)


if __name__ == "__main__":
    unittest.main()
