# Asset inventory

Written by `tools/inventory.py` from the files in `game/assets`. Where each thing comes from and under what licence: `ASSET_LICENSES.md`, sounds one by one: `AUDIO_ASSET_REGISTER.md`.

## Models

All built by the scripts in `art/` (Blender, no scene file is edited by hand). Triangles are counted once per mesh, not per copy in the room.

| file | objects | meshes | triangles | materials | clips | MB |
|---|---|---|---|---|---|---|
| `arm.glb` | 32 | 3 | 14,992 | 3 |  | 0.8 |
| `bits.glb` | 3 | 3 | 36,070 | 7 |  | 1.8 |
| `bulb.glb` | 3 | 3 | 6,052 | 2 |  | 0.3 |
| `cabinet.glb` | 15 | 7 | 15,937 | 7 |  | 0.9 |
| `cat.glb` | 3 | 3 | 7,376 | 2 |  | 0.3 |
| `clipboard.glb` | 4 | 4 | 816 | 3 |  | 0.0 |
| `console.glb` | 195 | 190 | 85,245 | 20 |  | 3.6 |
| `door.glb` | 25 | 19 | 74,235 | 8 |  | 3.6 |
| `east.glb` | 33 | 24 | 16,462 | 6 |  | 0.9 |
| `eye.glb` | 7 | 7 | 24,948 | 6 |  | 0.9 |
| `figure.glb` | 3 | 2 | 50,370 | 2 |  | 1.5 |
| `fish.glb` | 1 | 1 | 828 | 1 |  | 0.0 |
| `guard.glb` | 2 | 1 | 26,624 | 2 |  | 0.8 |
| `hand.glb` | 2 | 1 | 3,646 | 1 |  | 0.1 |
| `hand_long.glb` | 30 | 1 | 14,624 | 1 |  | 0.8 |
| `items.glb` | 27 | 26 | 10,562 | 4 |  | 0.5 |
| `monitor.glb` | 3 | 3 | 12,777 | 10 |  | 0.7 |
| `mouth.glb` | 1 | 1 | 7,252 | 1 |  | 0.3 |
| `mouth_face.glb` | 9 | 9 | 55,208 | 6 |  | 3.4 |
| `north.glb` | 21 | 19 | 42,229 | 10 |  | 2.3 |
| `papers.glb` | 5 | 4 | 7,680 | 3 |  | 0.4 |
| `pendant.glb` | 7 | 7 | 5,294 | 4 |  | 0.2 |
| `people/head_a.glb` | 77 | 7 | 18,386 | 6 |  | 1.8 |
| `people/head_b.glb` | 77 | 7 | 26,194 | 6 |  | 2.3 |
| `people/head_c.glb` | 77 | 7 | 14,828 | 6 |  | 1.5 |
| `people/head_d.glb` | 77 | 7 | 20,812 | 6 |  | 1.9 |
| `people/head_e.glb` | 77 | 7 | 16,494 | 6 |  | 1.7 |
| `people/head_f.glb` | 77 | 7 | 18,634 | 6 |  | 1.8 |
| `people/head_g.glb` | 77 | 7 | 19,520 | 6 |  | 1.8 |
| `people/head_t.glb` | 77 | 7 | 28,272 | 6 |  | 2.3 |
| `people/moves.glb` | 71 | 1 | 69 | 1 | 73 | 6.8 |
| `people/wear_cap_c.glb` | 71 | 1 | 2,036 | 2 |  | 0.1 |
| `people/wear_cap_f.glb` | 71 | 1 | 2,036 | 2 |  | 0.1 |
| `people/wear_coat.glb` | 71 | 1 | 9,882 | 4 |  | 0.4 |
| `people/wear_lab.glb` | 71 | 1 | 14,921 | 4 |  | 0.6 |
| `people/wear_suit.glb` | 71 | 1 | 12,487 | 4 |  | 0.5 |
| `people/wear_tall.glb` | 71 | 1 | 12,487 | 4 |  | 0.5 |
| `people/wear_tunic.glb` | 71 | 1 | 13,949 | 4 |  | 0.6 |
| `people/wear_uniform.glb` | 71 | 1 | 15,968 | 3 |  | 0.8 |
| `plantleaf.glb` | 1 | 1 | 1,202 | 1 |  | 0.1 |
| `sethome.glb` | 74 | 69 | 109,186 | 12 |  | 4.8 |
| `setprops.glb` | 37 | 35 | 43,877 | 4 |  | 2.0 |
| `setstore.glb` | 53 | 51 | 73,834 | 8 |  | 3.1 |
| `setwild.glb` | 23 | 22 | 35,166 | 2 |  | 1.7 |
| `setwork.glb` | 47 | 46 | 54,508 | 10 |  | 2.5 |
| `shell.glb` | 4 | 2 | 44,366 | 3 |  | 2.7 |
| `south.glb` | 24 | 17 | 36,330 | 7 |  | 1.9 |
| `tools.glb` | 7 | 6 | 11,462 | 5 |  | 0.5 |
| `vending.glb` | 168 | 164 | 369,230 | 13 |  | 10.2 |
| `west.glb` | 36 | 25 | 50,509 | 13 |  | 2.4 |

1,595,872 triangles in all files together.

## Pictures on the models

`col` colour, `nrm` relief, `orm` shade, roughness and metal. `w_` repeating surfaces of the places, `p_` patterns and signs, `S_` printed sheets.

| set | pictures | largest | MB |
|---|---|---|---|
| `people/coat` | 3 | 2048 x 1024 | 0.5 |
| `people/curl` | 1 | 512 x 512 | 0.4 |
| `people/eye_blue` | 1 | 512 x 512 | 0.1 |
| `people/eye_brown` | 1 | 512 x 512 | 0.1 |
| `people/eye_grey` | 1 | 512 x 512 | 0.1 |
| `people/hair` | 1 | 1024 x 1024 | 0.4 |
| `people/lash` | 1 | 512 x 512 | 0.1 |
| `people/legs` | 3 | 2048 x 2048 | 1.6 |
| `people/skin_a` | 3 | 2048 x 2048 | 2.9 |
| `people/skin_b` | 3 | 2048 x 2048 | 2.8 |
| `people/skin_c` | 3 | 1024 x 1024 | 1.0 |
| `people/skin_d` | 3 | 1024 x 1024 | 1.1 |
| `people/skin_e` | 3 | 1024 x 1024 | 1.3 |
| `people/skin_f` | 3 | 1024 x 1024 | 1.2 |
| `people/skin_g` | 3 | 1024 x 1024 | 1.0 |
| `people/skin_t` | 3 | 1024 x 1024 | 1.2 |
| `people/suit` | 3 | 2048 x 1024 | 0.8 |
| `people/top` | 3 | 2048 x 2048 | 1.7 |
| `S_desk` | 3 | 2048 x 2048 | 3.3 |
| `S_finds` | 3 | 1024 x 1024 | 1.2 |
| `S_leaves` | 1 | 1024 x 1024 | 0.5 |
| `S_pack` | 3 | 4096 x 4096 | 9.2 |
| `S_vend` | 3 | 4096 x 4096 | 13.5 |
| `beam` | 1 | 1024 x 1024 | 0.5 |
| `bits` | 3 | 4096 x 4096 | 38.9 |
| `bulb` | 3 | 512 x 512 | 0.4 |
| `cabinet` | 3 | 4096 x 4096 | 42.5 |
| `cat` | 3 | 1024 x 1024 | 2.2 |
| `clipboard` | 3 | 512 x 512 | 0.6 |
| `console` | 3 | 4096 x 4096 | 37.2 |
| `detail_a` | 1 | 4096 x 4096 | 15.6 |
| `detail_b` | 1 | 4096 x 4096 | 7.5 |
| `door` | 3 | 2048 x 2048 | 9.1 |
| `east` | 3 | 2048 x 2048 | 12.7 |
| `eye_iris` | 1 | 2048 x 512 | 1.3 |
| `eye_lids` | 2 | 2048 x 1024 | 4.4 |
| `eye_white` | 1 | 2048 x 2048 | 3.2 |
| `face` | 2 | 2048 x 2048 | 5.1 |
| `face_fold` | 1 | 1024 x 1024 | 0.5 |
| `figure` | 3 | 1024 x 1024 | 2.8 |
| `fish` | 3 | 512 x 512 | 0.5 |
| `founder` | 1 | 190 x 237 | 0.0 |
| `guard` | 3 | 1024 x 1024 | 2.5 |
| `hand` | 3 | 512 x 512 | 0.5 |
| `hand_pale` | 2 | 2048 x 2048 | 3.8 |
| `hand_skin` | 2 | 2048 x 2048 | 3.9 |
| `items` | 3 | 2048 x 2048 | 9.7 |
| `monitor` | 3 | 2048 x 2048 | 6.6 |
| `mouth` | 3 | 1024 x 1024 | 3.0 |
| `north` | 3 | 4096 x 4096 | 41.6 |
| `p_ patterns` | 11 | 2048 x 2148 | 1.3 |
| `papers` | 3 | 512 x 512 | 0.5 |
| `pendant` | 3 | 1024 x 1024 | 3.1 |
| `plantleaf` | 3 | 512 x 512 | 0.5 |
| `pr_board` | 2 | 4096 x 4096 | 16.9 |
| `pr_goods` | 2 | 4096 x 4096 | 8.3 |
| `pr_ink` | 2 | 4096 x 2048 | 1.3 |
| `pr_label` | 2 | 4096 x 4096 | 8.1 |
| `pr_paper` | 2 | 4096 x 4096 | 18.2 |
| `pr_plate` | 2 | 4096 x 4096 | 11.3 |
| `pr_room` | 2 | 4096 x 4096 | 8.9 |
| `pr_wall` | 2 | 4096 x 4096 | 20.8 |
| `print` | 1 | 4096 x 4096 | 9.8 |
| `sethome` | 3 | 2048 x 2048 | 13.7 |
| `setprops` | 3 | 2048 x 2048 | 13.6 |
| `setstore` | 3 | 2048 x 2048 | 12.9 |
| `setwild` | 3 | 2048 x 2048 | 13.7 |
| `setwork` | 3 | 2048 x 2048 | 12.7 |
| `shell` | 3 | 4096 x 4096 | 51.3 |
| `skin` | 1 | 1024 x 1024 | 2.6 |
| `sleeve` | 2 | 1024 x 1024 | 1.6 |
| `south` | 3 | 2048 x 2048 | 12.3 |
| `t_brick` | 2 | 128 x 128 | 0.0 |
| `t_carpet` | 2 | 128 x 128 | 0.1 |
| `t_concrete` | 2 | 128 x 128 | 0.0 |
| `t_dirt` | 2 | 128 x 128 | 0.1 |
| `t_foam` | 2 | 128 x 128 | 0.0 |
| `t_grass` | 2 | 128 x 128 | 0.1 |
| `t_planks` | 2 | 128 x 128 | 0.0 |
| `t_plaster` | 2 | 128 x 128 | 0.0 |
| `t_plate` | 2 | 128 x 128 | 0.0 |
| `t_rock` | 2 | 128 x 128 | 0.0 |
| `t_stripes` | 2 | 128 x 128 | 0.0 |
| `t_tally` | 2 | 128 x 128 | 0.0 |
| `t_tile` | 2 | 128 x 128 | 0.0 |
| `teeth` | 2 | 2048 x 1024 | 4.2 |
| `tools` | 3 | 2048 x 2048 | 9.4 |
| `uv` | 1 | 4096 x 4096 | 2.2 |
| `vend_smudge` | 1 | 1025 x 1880 | 0.9 |
| `vending` | 3 | 4096 x 4096 | 35.9 |
| `w_ surfaces` | 59 | 1024 x 1024 | 23.8 |
| `west` | 3 | 4096 x 4096 | 43.4 |

## Everything else

| kind | files | MB |
|---|---|---|
| sounds | 518 | 40.8 |
| sounds, uncompressed | 655 | 37.9 |
| fonts | 29 | 6.9 |
| icons | 31 | 0.2 |
| papers while reading | 44 | 2.9 |
| baked light | 1 | 1.2 |
| shaders | 25 | |
