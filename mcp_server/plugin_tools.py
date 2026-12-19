"""Tools that work with the other extensions installed in the user's SketchUp (standard library only)."""
from __future__ import annotations

import time

RECIPES = ["tube", "loft", "loft_path", "skin", "thicken", "bend", "smooth", "gypsum_ceiling"]
IDS = {"type": "array", "items": {"type": "integer"}, "description": "persistent ids of the entities to select first"}

TOOLS = [
    {"name": "list_plugins", "read_only": True,
     "description": "Extensions installed in the user's SketchUp: name, version, author, loaded or not, how many commands can be "
                    "started from here, and the ready build recipes (plugin_build) that work with them. Read the skill "
                    "'sketchup-plugins' for what each one is good for.",
     "schema": {"type": "object", "properties": {
         "query": {"type": "string", "description": "only those whose name, author or description contains this"}}}},
    {"name": "plugin_commands", "read_only": True,
     "description": "Commands (toolbar buttons and menu items) of the installed extensions that plugin_run can start.",
     "schema": {"type": "object", "properties": {
         "plugin": {"type": "string", "description": "extension name or part of it, e.g. 'Curviloft', 'artisan', 'jhs'"},
         "query": {"type": "string", "description": "only commands whose text contains this"}}}},
    {"name": "plugin_run", "read_only": False,
     "description": "Starts a command of an installed extension on chosen entities: selects `ids` (or opens the group `open` and "
                    "selects its faces/edges), answers the command's input box with `inputs`, types `values` into its tool and "
                    "presses Enter with `finish`. Returns what changed, the new entities, the input fields it asked for, its "
                    "messages and how many undo steps it made. Call with ask: true first to see the fields without running it. "
                    "Licence, update, uninstall and web commands are never started.",
     "schema": {"type": "object", "properties": {
         "command": {"type": "string", "description": "text of the command, from plugin_commands"},
         "plugin": {"type": "string", "description": "extension name, when the text alone is not unique"},
         "ids": IDS,
         "open": {"type": "integer", "description": "id of a group to open; its contents are selected instead of ids"},
         "take": {"type": "string", "enum": ["all", "faces", "edges"], "default": "all", "description": "what to select inside `open`"},
         "ask": {"type": "boolean", "default": False, "description": "only report the input fields; the box is then cancelled"},
         "inputs": {"description": "answers: {part of the field label: value} or a list in field order; lengths in millimetres"},
         "values": {"type": "array", "items": {"type": ["string", "number"]},
                    "description": "typed into the tool's measurement box one after another"},
         "finish": {"type": "boolean", "default": False, "description": "press Enter so the tool makes its result"},
         "confirm": {"type": "boolean", "default": True, "description": "answer to the command's yes/no questions"},
         "allow_window": {"type": "boolean", "default": False, "description": "let the command open its own window for the user"},
         "leave_tool": {"type": "boolean", "default": False, "description": "leave the tool active so the user goes on by hand"}},
         "required": ["command"]}},
    {"name": "plugin_build", "read_only": False,
     "description": "Builds a finished piece with the installed extensions (millimetres). recipe: tube {points|id, diameter, "
                    "precision}; loft {sections:[{center,radius,sides,normal}|{points,closed}], thickness}; loft_path {sections(2), "
                    "path, thickness}; skin {curves(3-4 touching), thickness}; thicken {id, thickness}; bend {id, angle (+ = ends "
                    "towards +Y), segments}; smooth {id, iterations}; gypsum_ceiling {length, width, height, at, angle, preset}. "
                    "All but thicken/bend/smooth make a new group; every recipe takes name, material and tag. list_plugins shows "
                    "which recipes are ready on this computer.",
     "schema": {"type": "object", "properties": {
         "recipe": {"type": "string", "enum": RECIPES},
         "params": {"type": "object", "description": "parameters of the recipe"}},
         "required": ["recipe", "params"]}},
]
NAMES = {t["name"] for t in TOOLS}


def handle(name: str, args: dict, call, wait: float = 0.5, tries: int = 50) -> dict:
    result = call(name, args)
    if name == "plugin_build" and result.get("pending"):
        params = dict(args.get("params") or {}, known=result.get("known", []))
        for _ in range(tries):  # the extension works the template out in its own window
            time.sleep(wait)
            result = call(name, {"recipe": args["recipe"], "params": params})
            if not result.get("pending"):
                return result
        raise RuntimeError("The extension's window did not build the ceiling. Check the template name (preset) and that the room "
                           "is at least 1500 mm each way; the window shows its own message.")
    return result
