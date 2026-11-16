# Key art and the key-art loop (2026-11-16)

| File | What | Size |
|---|---|---|
| `../../assets/art/keyart_two_slots.png` | "The two slots": Rue in Arin's room, the CRT showing Slot 1 full and Slot 2 almost empty | 1344×752 |
| `keyart_then_and_now.png` | The festival lantern, then and now | 1344×752 |
| `keyart_the_edge.png` | Rue at the Edge, the cursor coming down | 1344×752 |
| `steam_header_21x9.png` | Save-select header with the title | 1344×576 |
| `keyart_loop.mp4`, `keyart_loop.webm` | "The two slots", animated: 8 s, 30 fps, seamless on repeat, no sound, no text | 1344×752 |

## Where they come from

- **The stills are AI-generated** (Higgsfield, GPT Image model, medium quality, 1k), refined from drafts that used the game's own screenshots as references. If any of them is used on a store page, **declare AI-generated content** in the Steam submission. They are 1k: fine for social posts and the press kit and for Steam's 920×430 header; the 3840×1240 library hero needs a 2k regeneration or an upscale.
- **The loop is not AI video.** It is the "two slots" painting, unchanged, with a shader on top (`shaders/keyart_loop.gdshader`, scene `scenes/keyart_loop.tscn`):
  - the CRT's light breathes, and a soft refresh band rolls down the glass once per loop;
  - dust falls through the light, and the window's stars twinkle;
  - Rue's eye glows slowly;
  - at about 5.4 s, one ~0.2 s cyan/magenta registration error, 2 px, on her outline only (her face is masked out). `glitch = 0` removes it, for a reduced-flashing setting;
  - every motion is periodic in 8 s, so the last frame flows into the first.

  Rue herself does not move: it is one flat painting. Real character motion would need a generated video (about 14 Higgsfield credits for an 8 s Kling 3.0 pro clip).

## Re-rendering the loop

```sh
tools/render_keyart_loop.sh [out_dir]   # needs Godot 4.3, ffmpeg (xvfb-run on a server)
```

## Not in the game (yet)

The art, the shader and the scene are excluded from every export (`export_presets.cfg`), so the web build doesn't grow. To use the loop behind the title menu, instance `scenes/keyart_loop.tscn` under the title and remove the three entries from `exclude_filter`. That is the author's call, because of the AI disclosure.
