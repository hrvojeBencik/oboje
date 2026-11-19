# Oboje video 01: "Did we already buy milk?"

A vertical (9:16) video of about 19 seconds for TikTok and Instagram Reels.

| Time | Shot | Made by |
|---|---|---|
| 0.0–3.6 s | Ana in the dairy aisle holding milk, unsure. Caption: *Did we already buy milk?* | AI (Veo / Flow) |
| 3.6–12.6 s | Real Oboje screens, animated: "Luka ticked Milk", Milk in the cart, who paid what | `scripts/render_app.py` |
| 12.6–15.8 s | Ana smiles and puts the milk back. Caption: *No more double milk.* | AI (Veo / Flow) |
| 15.8–18.8 s | End card: Oboje, "Lists & money for two.", store line | `scripts/render_end.py` |

## Files

- `flow-prompts.md`: the reference image prompt and both video prompts.
- `post.md`: captions, hashtags and a checklist for posting.
- `make.sh`: builds the final video in one command.
- `final/`: output. `oboje-video-01-PREVIEW.mp4` uses placeholders where AI clips are
  missing; `oboje-video-01.mp4` is the real one.

## Making the video

1. **Get the two AI clips**, either way:
   - *Ask Claude:* top up the Gemini API prepaid credits at https://ai.studio/projects (about $5–10
     covers this video, including retakes), then ask Claude to generate the clips. It uses the
     prompts in `flow-prompts.md`.
   - *Or in Google Flow yourself:* open https://labs.google/flow, start a new project, and follow
     `flow-prompts.md`. Download the two clips and save them as `clips/shot1.mp4` and
     `clips/shot2.mp4`.
2. **Build:** `./make.sh`. It writes `final/oboje-video-01.mp4`.
3. **Post:** follow `post.md`.

The app section uses the real store screenshots from `store/screens/en/`. If those change,
run `./make.sh` again and the video updates.
