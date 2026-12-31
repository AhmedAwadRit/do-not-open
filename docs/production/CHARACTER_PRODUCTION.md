# People

How everybody in the game is made, and what to do to add or change somebody. Movements have their own page, `ANIMATION_LIBRARY.md`; sources and licences are in `ASSET_LICENSES.md`.

## The rule behind it

The old figures came apart (hair beside the head, arms beside the shoulder) because every part was its own object at its own place. Now a person is **one skeleton of 69 bones**, and every part is skinned to it: head with hands, clothes, cap. Nothing is placed by hand, so nothing can come loose. Hair roots are painted on the scalp, and the strips of strands start on that same skin.

All bones rest with their axes along the world's. A pose is therefore only a turn, and one clip fits every body.

## What lies where

| File in `game/assets/models/people/` | What | Triangles | MB |
|---|---|---|---|
| `head_a` ... `head_g.glb` | seven people: head, hands, eyes, lashes, teeth, hair | 14,828 – 26,194 | 1.5 – 2.3 |
| `head_t.glb` | the tall figure, longer in every limb | 28,272 | 2.3 |
| `wear_uniform.glb` | shirt, tie, straps, badge, belt, trousers, shoes | 15,968 | 0.75 |
| `wear_suit.glb`, `wear_tall.glb` | jacket, shirt, trousers, shoes | 12,487 | 0.54 |
| `wear_tunic.glb` | buttoned tunic with belt | 13,949 | 0.62 |
| `wear_lab.glb` | long coat: laboratory, robe, housecoat, overall, and the children | 14,059 | 0.61 |
| `wear_coat.glb` | the older coat with a tabard; nobody in the cast wears it now | 9,882 | 0.44 |
| `wear_cap_c.glb`, `wear_cap_f.glb` | peaked cap, fitted to heads c and f | 2,036 | 0.13 |
| `moves.glb`, `moves.json` | 73 clips and their facts | | 6.75 |
| `skin_*`, `top_*`, `legs_*`, `suit_*`, `coat_*`, `eye_*`, `hair_col`, `curl_col`, `lash` | pictures | | 18.4 |

Together about 43 MB; the limit was 60. Skins of a and b are 2048 pixels wide, the others 1024.

`wear_*.glb` keep their finished `.import` files in git. A fresh copy cannot load a model whose `.import` has no `path=` line; that happened once with the long coat.

## From the source to the game

Raw files go to `art/source/mh_system/` and `art/source/cmu/` (not in git). Then, in this order:

```
bash tools/blend.sh art/people_cast.py                                  # shapes of the bodies, needs the MPFB2 extension
bash tools/lock.sh blender 2 1200 python art/people_head.py a b ...     # skins, eyes, lashes, brows, face shapes, hair; one at a time
python art/people_hair.py                                               # the sheet of strands
python art/people_wear.py uniform suit tunic lab ...                    # clothes and their sheets
bash tools/blend.sh art/people_lite.py -- lab ...                       # fewer triangles where nobody sees it
python art/people_out.py heads a b ... | wear lab ...                   # writes the .glb files
python art/people_anim.py                                               # the clips
GD_TIME=900 bash tools/gd.sh --headless --import                        # then commit .glb and .import together
```

`people_base.py` reads the base mesh, `people_mesh.py` holds the skeleton, the weights and the glTF writer, `people_tex.py` the texture tools, `people_view.py` a small software camera for judging shapes without Blender or Godot.

## Somebody new

Usually a line in `CAST` at the top of `game/view/person.gd` is enough: `head`, `wear`, colours (`shirt` or `suit`, `legs`), `size`, and if wanted `cap`, `child` (a larger head on a small body), `wet`, `still`. A cap exists only for heads c and f.

```gdscript
var p := Person.new(); add_child(p); p.build("relief")        # second value: 2 close up, 1 in the room, 0 one of many
await p.walk_to(Vector3(0.4, 0, 1.2), 1.1, PI)                # plants the feet, turns at the end, then `arrived`
p.act("watch"); p.look_at_point(camera_position)
```

Never move a person up and down or tilt them to suggest walking. Move the node or call `walk_to`; the feet follow by themselves.

A new head is an entry in `HEADS` (`people_cast.py`), one in `LOOK` (`people_head.py`) and one in `LOOK` (`person.gd`).

## Materials

- **Skin**: colour, normal, roughness and occlusion per person, with subsurface light from detail 1 up.
- **Eyes**: the white is deliberately grey (albedo 0.56). At 0.80 the eyes glowed in a face that stood in shadow.
- **Cloth**: `cloth.gdshader`, tint times sheet, with a fine weave that does not depend on the sheet's resolution.
- **Hair**: `hair.gdshader` for strands, `curl.gdshader` for short curls. Colour and share of grey come from `LOOK`.
- **Statue**: `carve(material, hair_colour)` turns a person to stone; `freeze()` holds the pose.

## Looking at them

`game/tests/people.tscn` draws strips and sheets: `turn=`, `face=`, `back=` (head from behind, close), `walk=`, `sat=`, `stroll=`, `acts=all`, `cast`. Judge from the views the game really has: the back of the head and the collar at 30 to 50 cm in the lift, the face by torchlight, the whole person on the green monitor.
