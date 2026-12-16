---
name: sketchup-ruby-cookbook
description: Tested SketchUp Ruby API recipes and traps for the run_ruby tool, for shapes no builder covers - safe boxes whatever the face normal, stacking by bounds, walls with openings from coplanar faces, gable and hip roofs, inside-out shells and how to fix them, rafters at a slope, arrays (joists, studs), Follow Me along a path, walking nested groups, world vs local coordinates, components with movable parts (door on a hinge), camera changes that do not wait, and the API mistakes that silently go wrong (Group#subtract reversed, no Model#undo, find_entity_by_id, naming a copy makes it unique). Adapted from the MIT-licensed sketchup-mcp2 cookbook. Triggers - run_ruby, Ruby, SketchUp API, script, custom shape, follow me, pushpull, roof by faces, inside out, reversed faces, nested group coordinates, روبي، سكربت سكتش أب، شكل مخصص، فولو مي، دفع وسحب، أوجه مقلوبة، إحداثيات المجموعة.
---
# SketchUp Ruby cookbook for run_ruby (وصفات روبي لسكتش أب)

> بالعربية: عندما لا توجد أداة بناء جاهزة، يكتب Claude كود Ruby عبر `run_ruby`. هذه المهارة تعطيه وصفات
> مجرّبة: صندوق يُدفع دائماً للأعلى، جدار بفتحة، سقف جملوني وهرمي، Follow Me. وتشرح كيف يصلح الأوجه
> المقلوبة، وتحذّره من أخطاء الـAPI التي تفشل بصمت.

## When to use
- Only when no builder fits (check `list_builders` and the domain skill first). Builders validate, convert units
  and report; `run_ruby` does none of that.
- When reading or repairing geometry the builders did not make (imported models, the user's own work).

## Engineering standards (conventions of run_ruby in this extension)
| Item | Rule | Source |
|---|---|---|
| Helpers available | `model`, `ents`, `mm(v)` (mm → inch), `pt(x, y, z)` in mm, `mat(key)`, `tag(key)`, `build(name, params)` | `mcp_server/sketchup_mcp_server.py` (run_ruby) |
| Undo | the whole snippet is already ONE undo step: do **not** call `start_operation` yourself | `core/dispatcher.rb` |
| Units inside the API | inches; read back with `× 25.4` | SketchUp Ruby API |
| Blocked | file, system and network calls | this extension's run_ruby gate |
| Ruby version | SketchUp 2022 = Ruby 2.7 (no Ruby 3 syntax) | `docs/CONVENTIONS.md` |

## Expert design rules
- **Check the face normal before every `pushpull`.** SketchUp decides a new face's front from the vertex order,
  but a horizontal face on z = 0 is always turned down, and a face added next to others copies their orientation.
- **One solid per group.** Faces that touch inside the same entities merge; put each part in its own group.
- **Decide orientation once per shell**, never face by face (see the recipe).
- **Name the original before copying** a group; naming a copy makes it unique.
- **After every snippet**: `capture_view` and read the bounds you expected.

## Recipes
**Safe box (always extruded upward):**
```ruby
# a lambda, not a def: a def inside run_ruby becomes a global method in SketchUp's Ruby session
box = lambda do |parent, x, y, z, w, d, h|
  g = parent.add_group
  f = g.entities.add_face(pt(x, y, z), pt(x + w, y, z), pt(x + w, y + d, z), pt(x, y + d, z))
  f.reverse! if f.normal.z < 0
  f.pushpull(mm(h))
  g
end
b = box.call(ents, 0, 0, 0, 600, 400, 720); b.name = 'Base unit'; b.layer = tag(:furniture)
```

**Stack on top of another group** (bounds are in the parent's space; top-level = world):
```ruby
top_mm = other.bounds.max.z * 25.4
box.call(ents, 0, 0, top_mm, 600, 400, 30)
```

**Wall with an opening:** draw the outer face, then a coplanar face for the opening in the same entities;
SketchUp cuts the hole (the outer face gets 2 loops); push the outer face.
```ruby
g = ents.add_group; e = g.entities
outer = e.add_face(pt(0, 0, 0), pt(3000, 0, 0), pt(3000, 0, 3000), pt(0, 0, 3000))
hole  = e.add_face(pt(1000, 0, 800), pt(2000, 0, 800), pt(2000, 0, 2000), pt(1000, 0, 2000))
hole.erase! if hole && hole.valid?   # the opening face itself is removed
outer.reverse! if outer.normal.y < 0
outer.pushpull(mm(200))
```

**Gable roof** (two slopes + two gable triangles, building `w` × `l`, eaves at `z0`, ridge `r` higher):
```ruby
w, l, z0, r = 4000, 6000, 3000, 1500
g = ents.add_group; e = g.entities
e.add_face(pt(0, 0, z0), pt(0, l, z0), pt(w / 2.0, l, z0 + r), pt(w / 2.0, 0, z0 + r))
e.add_face(pt(w, 0, z0), pt(w / 2.0, 0, z0 + r), pt(w / 2.0, l, z0 + r), pt(w, l, z0))
e.add_face(pt(0, 0, z0), pt(w, 0, z0), pt(w / 2.0, 0, z0 + r))
e.add_face(pt(0, l, z0), pt(w / 2.0, l, z0 + r), pt(w, l, z0))
```
Hip roof: ridge along the long side, inset half the short side from each end; two trapezoids + two triangles.
Prefer the `pitched_roof` builder when it fits.

**Inside-out shell fix** (faces built one by one can all point inward):
```ruby
faces = g.entities.grep(Sketchup::Face)
pts = faces.flat_map(&:vertices).uniq.map(&:position)
c = Geom::Point3d.new(pts.sum(&:x) / pts.size, pts.sum(&:y) / pts.size, pts.sum(&:z) / pts.size)
f = faces.first
fp = f.vertices.map(&:position)
m = Geom::Point3d.new(fp.sum(&:x) / fp.size, fp.sum(&:y) / fp.size, fp.sum(&:z) / fp.size)
faces.each(&:reverse!) if f.normal.dot(m - c) < 0
```
Valid for convex bodies (the vertex mean lies inside). A shell with no inside (a roof) is checked against the
direction you want, e.g. normals with z > 0.

**Member at a slope** (rafter): build it flat, then rotate about Y and move: `g.transform!(move * rotate)`
with `Geom::Transformation.rotation(ORIGIN, Y_AXIS, angle)` and `Geom::Transformation.translation(pt(x, y, z))`.

**Array** (joists, studs, balusters): loop with a step; above ~20 copies make ONE component definition and
`add_instance` it (fast, and it exports as one shared mesh to Blender).

**Follow Me** (beam ring, cornice on a path): add the path edges and a profile face at the path start, then
`profile.followme(path_edges)`. Prefer the `crown_moulding` / `cornice_band` builders where they fit.

**World coordinates of nested geometry:** `world = group.transformation * vertex.position`; for deeper
nesting multiply the parents' transformations from the outside in.

**Movable parts:** each door/drawer is its own component inside the parent; open it by rotating the instance
about its hinge axis: `door.transform!(Geom::Transformation.rotation(hinge_pt, Z_AXIS, 90.degrees))`.

## Common mistakes (silent failures)
| Mistake | Fix |
|---|---|
| `model.entities.find_entity_by_id(id)` | `model.find_entity_by_id(id)` |
| `a.subtract(b)` expecting a − b | `Group#subtract` is reversed: `tool.subtract(target)` gives target − tool (and needs SketchUp Pro) |
| `model.undo` | does not exist; use the `undo` tool (it also waits for SketchUp) |
| `bounds1 + bounds2` | no `+`: collect min/max yourself or `BoundingBox#add` |
| `vertex.position` taken as world | it is local; multiply by the transformations |
| naming a copy of a group | makes the copy unique; name the original before copying |
| `Sketchup.send_action('viewIso:')` then capture | asynchronous: set `view.camera = Sketchup::Camera.new(eye, target, up)` instead |
| editing one copy of a shared component | changes every copy; `make_unique` first if only one should change |

## Sources
- zinin/sketchup-mcp2 – *SketchUp Ruby Cookbook* and modelling strategy (MIT licence) – https://github.com/zinin/sketchup-mcp2/blob/main/docs/sketchup-ruby-cookbook.md
- SketchUp Ruby API – Face, Group, ComponentInstance, Transformation, View – https://ruby.sketchup.com/
