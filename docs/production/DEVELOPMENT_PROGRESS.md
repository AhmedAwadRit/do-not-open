# Progress

Newest first. Facts only: what is in the last commit and how it was checked.

## 30 December 2026

- **Rules:** ten covers on the desk, journal, new documents, new writing for the violet lamp, all behind `GameRules.PANELS` (off). `tests/run.gd`: 4786 of 4786.
- **Surfaces:** every model of the room baked again at 2048 (shell 4096) from scanned materials, close-up detail in the shader. Seen in the game.
- **Torch:** new light pattern, soft edge, dust, filament that warms and cools. Seen in the game.
- **Monitor:** new tube shader, 640 x 408 picture. Seen in the game.
- **Bounced light:** the room passes light on (baked voxels, live lamps). Seen in the game; too slow above Medium, being measured.
- **Violet lamp:** ink that answers to a real lamp with shadow. Compiles; not yet looked at.
- **Endings:** own scenes per ending possible, review gallery with six moments, sound and film. Compiles; not yet run.
- **Tools:** private test copies, fair queue, compile check, cost of every effect.

### Tools that were tried and left out

| Tool | Why |
|---|---|
| Rendering on the graphics card in Blender | resets the display driver on this PC; baking on the processor instead |
| Godot MCP servers | each opens its own editor; the scripts in `tools/` do the same with less memory |
| ElevenLabs, Meshy and other paid generators | cost credits; not allowed without your word |

### What went wrong and what was done

- The graphics driver was lost twice while the highest level was switched at 3072 x 1795. Heavy effects are now measured one by one in a small window.
- Six half-finished scripts stopped the game for everyone. Since then everybody tests in a private copy.
- One scan could not be read because its path was longer than 260 letters. Names are short now.
