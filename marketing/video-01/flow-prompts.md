# Flow prompts: video 01, "Did we already buy milk?"

You need two AI clips of the same woman (Ana). Generate the reference image first, then use it
as an "ingredient" in both video prompts so she looks the same in both shots.

Settings for every generation: **aspect ratio 9:16 (portrait)**, model **Veo 3.1 Fast**
(cheapest that looks good; use Quality only for a final re-take), 8 seconds, audio on.
Generate 2 variants per prompt and keep the best. 1080p download.

---

## 0. Reference image: "Ana" (Nano Banana / image generation)

```
Photorealistic portrait photo of a woman in her late 20s, natural everyday look:
shoulder-length wavy dark brown hair, light olive skin, minimal makeup, wearing an
oversized cream knit sweater and a dark green wool coat open over it, small gold hoop
earrings. Standing in a bright modern European supermarket dairy aisle, softly blurred
shelves behind her. Relaxed neutral expression. Shot on iPhone, natural store lighting,
authentic, unstaged, slight film grain. Vertical framing, waist up. No text, no logos.
```

Save it as `refs/ana.png`.

---

## 1. Shot 1: the hook (saved as `clips/shot1.mp4`)

Ingredient: `ana.png`

```
Vertical handheld smartphone-style video. The woman from the reference image stands in
the dairy aisle of a bright modern European supermarket holding a one-litre carton of
milk. She pauses, frowns slightly and looks at the carton, then glances up as if trying
to remember whether they already bought it. She pulls her phone out of her coat pocket
and looks down at it; the phone screen faces away from the camera and is never visible.
Slow push-in. Natural supermarket lighting, realistic, authentic, unstaged, shallow
depth of field. Audio: quiet supermarket ambience, soft distant chatter, a trolley
rolling past. No dialogue, no music, no on-screen text, no brand logos on packaging.
```

The edit uses 3.6 s starting at 0.3 s. The best part is the pause and the phone coming out.

## 2. Shot 2: the payoff (saved as `clips/shot2.mp4`)

Ingredient: `ana.png`

```
Vertical handheld smartphone-style video, same supermarket dairy aisle. The woman from
the reference image looks up from her phone, smiles with relief and a small amused
shake of the head, puts the carton of milk back on the shelf, and walks out of frame
with her basket. The phone screen is never visible to the camera. Natural supermarket
lighting, realistic, authentic, warm and light-hearted. Audio: quiet supermarket
ambience, footsteps. No dialogue, no music, no on-screen text, no brand logos.
```

The edit uses 3.2 s starting at 0.6 s.

---

## What to avoid (why some takes fail)

- **Visible phone screens.** Veo draws fake, melting UI. The real app is shown by the
  animated section, so keep screens turned away.
- **Text and labels.** Veo misspells them. Captions are added by the build script.
- **Fast motion and hands near the face.** They distort first. If a take has a warped
  hand or face, regenerate; don't try to save it.
- **If Ana looks different between shots,** make sure the same ingredient image is attached
  to both prompts, and keep her clothes described the same way.
