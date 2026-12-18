"""Design DNA: validated analyses of reference images, project DNA, the style library and their MCP tools.

`report`, `library`, `lighting`, `kitchen`, `layout` and `tool_defs` need only the standard library.
The data models and the tool handlers need pydantic >= 2 (`pip install pydantic`), so they are imported
on first use: the MCP server starts, and lists these tools, on a Python without pydantic.
"""
from __future__ import annotations

_EXPORTS = {name: ".models" for name in ("SCHEMA_ANALYSIS", "SCHEMA_DNA", "SCHEMA_STYLE", "DesignAnalysis",
                                        "DesignDNA", "StyleDNA", "Tagged")}
_EXPORTS.update({"validate": ".validation", "validate_file": ".validation"})


def __getattr__(name):
    if name not in _EXPORTS:
        raise AttributeError(name)
    import importlib
    return getattr(importlib.import_module(_EXPORTS[name], __name__), name)
