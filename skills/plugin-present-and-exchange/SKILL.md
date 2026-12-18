---
name: plugin-present-and-exchange
description: Presentation, rendering, cloud and engineering extensions installed in SketchUp - Lumion LiveSync, Advanced Camera Tools, Trimble Connect, SketchUcation and 3skeng Engineering - what each is for, what the user must do themself (sign-in, licence, live link), and how to prepare the model for them from here. Use when the user mentions Lumion, film cameras, aspect ratio, sharing to Trimble Connect, or pipes and steel with 3skeng.
---
# Present and exchange (العرض والتبادل)

> بالعربية: Lumion والكاميرات وTrimble Connect. هذه الإضافات لا تُشغَّل من هنا، لكن Claude يجهّز النموذج لها.

## Lumion (LiveSync)
1. Prepare: one material per finish (Lumion replaces by material), no default-coloured visible faces, `performance_audit` first.
2. Front faces outward (skill `plugin-select-clean-organise`).
3. `save_model`, then the user presses the LiveSync button in SketchUp with Lumion open.
4. Trees, people and cars come from Lumion's library: leave simple place-holders at the right position.

## Advanced Camera Tools
Real film cameras with focal length and aspect mask. Create the view here with `set_camera` / `view_preset` and `create_scene`; the user adds the physical camera when the frame must match a film back.

## Trimble Connect
Cloud folders and references. Signing in and uploading are done by the user. Export first with `save_model` or `export_model`.

## SketchUcation
Extension store and manager. Never started from here: installing, updating and removing extensions is the user's decision. Extensions that report a missing file can be reinstalled there.

## 3skeng Engineering 2021
Pipes, steel profiles and mechanical parts. It offers no command that can be started from code; the user opens it from Tools. From code: `column`, `beam`, the recipe `tube` for pipes, and the skill `mep-coordination` for routes.

## Images without any of them
`build display_mode {"mode": "interior"}` then `set_shadows` and `capture_view`: in a closed room cast shadows make everything flat, this look shades the cushions and folds instead.

## Common mistakes
- Sending the model with hidden reference geometry: check with `list_tags` and hide or delete it first.
