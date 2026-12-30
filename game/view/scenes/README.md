# Scenes of the endings

One file per drawer of the filing cabinet, one function per ending, named exactly like the ending's id.

```gdscript
extends RefCounted
var st: Stage ## everything you need: room, you, ui, snd, D (things you add), base (the camera)

func wetpaint() -> void:
	st.dress()                                   # keep the ordinary preparations of this ending, or leave the line out
	st.mark("reveal")                            # review pictures are taken here
	await st.move(Vector3(0, 1.5, 0.9), st.DOOR, 1.6)
	st.mark("peak")
	await st.wait(1.2)
```

- `await` everything that takes time through the stage (`st.tw`, `st.wait`, `st.move`): then a click can end the scene at any moment.
- Undo what you change in the room with `st.undo.append(func(): ...)`.
- Functions starting with `_` are helpers.
- Mark at least `reveal` and `peak`; `key` and `resolve` where they exist.
- No scene waits for the player and none is longer than 14 seconds, except where the joke is the waiting.
