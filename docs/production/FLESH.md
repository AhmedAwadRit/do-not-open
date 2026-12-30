# Eye, mouth and hands

Everything in the game that is alive and seen from closer than arm's length. Shapes and pictures are made by Python
(`art/flesh*.py`), movement and light by Godot (`game/view/eye.gd`, `mouth.gd`, `arm.gd`, `hands.gd`, `gap_hand.gd`,
shaders `eye film iris lids skin cloth face tooth wet` with the shared `flesh.gdshaderinc`).

## Making them again

    bash tools/blend.sh --background --python art/flesh_base.py      # once: base meshes from MPFB2 into art/build/flesh/*.npz
    python art/flesh.py skin,sclera,iris,eye,lids                    # the eye
    python art/flesh.py hands,longhand                               # arm.glb and hand_long.glb with their pictures
    python art/flesh.py mouth                                        # mouth_face.glb, face_*, teeth_*
    python art/flesh.py hands_mesh,longhand_mesh,mouth_mesh          # the shapes only, no pictures

`flesh_unwrap.py` runs in Blender by itself when a hand has no unwrap yet. Delete `art/build/flesh/hand_uv_*.npz` after
changing which faces belong to a hand (`CUT`). After any change: `bash tools/gd.sh --headless --import`.

## Test pictures

    bash tools/gd.sh --resolution 1280x720 --windowed res://tests/flesh.tscn -- --fresh out=ABS_DIR only=eye,lids,eyetorch,wire,peephole,mouth,arms,gap,hold,use,orbit

`hold ids=mug,axe` shows only those things. `orbit` goes round eye, mouth, hand and gap hand, first lit, then in clay.

## The eye (`Eye`)

Radius 1 in the model, scaled by `build(radius)`. It looks along +z; the inner corner is at +x.

| Part | How |
|---|---|
| Ball | cornea bulge in the profile; the white has vessels at two depths, painted as branching walks that taper, denser at the corners |
| Iris and pupil | not on the surface: the eye shader bends the view ray at the cornea and marches it into a cone with fibres, collarette and crypts; the pupil is a hole in that cone |
| Tears | a second shell with only its reflections, a meniscus along the lower lid, slightly uneven so that lights wobble in it |
| Lids | upper and lower with thickness, wet edge, lashes, caruncle, inner fold; they turn about the x axis in the vertex shader, so a blink costs nothing |

    var e := Eye.new(); add_child(e); e.build(0.24)
    e.look(world_point)    e.light(0..1)    e.recognise()    e.forget()    e.blink()    e.bare()   # ball only, for a face with its own lids

Jumps last 21 ms + 2.2 ms per degree, tiny ones come every 0.35 to 1.1 s, and every 0.9 to 2.8 s it looks at another part of
you. Small movements of the target are followed slowly. A blink closes in 85 ms and opens again over about a quarter of a second.
The pupil answers light 0.2 s late, closes quickly and opens slowly. `recognise()` widens the pupil and holds the eye still.

## The mouth (`Mouth`)

Life size in metres in the file; `build(size)` multiplies. The middle of the lips is the origin.

    var m := Mouth.new(); add_child(m); m.build(11.0)
    m.smile(0..2)   m.open(0..1)   m.chew()   m.look(world_point)   m.breathe(dt)

`smile` 0.4 is a closed smile, 1 shows the teeth, above 1 the corners travel on past the place where a smile ends.
28 teeth, each lofted on its own from its type's outline (incisor, canine, premolar, molar), with its own size, tilt, wear and
stain; gums that follow every tooth with papillae between them; palate with rugae, uvula, throat that turns out of sight; tongue;
eight threads of spit that stretch with the jaw. The jaw turns about the real joint (`JAW`), 20 degrees at `open(1)`: that is the
angle at which the lower teeth follow the open shape of the skin best (mean error 0.8 mm at life size).

## Arms and hands (`Arm`, `Hands`)

`Arm` is one arm: 29 bones (25 of them in the hand, the five fingertips counted), posed by 22 angles in degrees. The left arm is the same model in a mirror.
`put(wrist, shoulder, elbow_side)` is the two-bone reach, with the twist of the wrist spread along the forearm.
`grasp(solids, open, shut)` closes each finger joint by joint until its pads touch the real triangles of the thing.

`Hands` is both arms of the player. The interface asked for:

    build(room, player)   update(dt, t, speed)   hold(id, node)   use(kind, target, normal)

`kind`: press thumb dial key lever flat knock drawer pick inspect flinch. `DOES` says which kind belongs to which thing in the
room; a new clickable thing gets `press` when it is not in the table. `AS` says how an item is held (sheet, small, round, rod,
under, neck); an item that is not in the table is sorted by its size. Grips are worked out once per item and kept.
The game never waits for the hand: `main.gd` tells it what was used (`you.touch(h)`) and carries on.

## The hand in the gap (`GapHand`)

    var h := GapHand.on_leaf(room.n.door_leaf, 1.22)     # finds the free edge of the leaf by itself
    h.reach_through(0..1)   h.search(dt)   h.grip(world_point)   h.let_go()   h.lurk(camera, dt)

