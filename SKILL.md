---
name: quiz-com-vn
description: >-
  Use this skill when the user asks to create, edit, localize, or upgrade Vietnamese interactive
  quizzes on Quiz.com (https://quiz.com/edit/new/ or https://quiz.com/edit/<id>/), including
  multi-round cultural/music/history/food/geography games with Vietnamese (Linh) TTS, YouTube
  V-Pop & classic music clips, progressive image reveals, and free Vietnam map Pinpoint questions.
---

# Quiz.com Vietnam Quiz Creator (`quiz-com-vn`)

Runbook for designing, validating, and building multi-round Vietnamese multimedia quizzes on `https://quiz.com/` via the browser subagent.

- **Design patterns & host lobby settings**: [patterns-vi.md](./references/patterns-vi.md)
- **Vietnam blank map coordinates (`960x1880` px)**: [vietnam-map-coords.md](./references/vietnam-map-coords.md)
- **4-round reference blueprint**: [cam-ky-thi-hoa.json](./examples/cam-ky-thi-hoa.json)
- **Pre-flight validator script**: [validate_quiz.ps1](./scripts/validate_quiz.ps1)

## 1. Pre-Flight & Blueprint Validation

1. Draft a JSON quiz blueprint modeled on [cam-ky-thi-hoa.json](./examples/cam-ky-thi-hoa.json) and validate all character limits, timers, voices, and aliases locally *before* automating the browser:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "<skill_dir>\scripts\validate_quiz.ps1" -Path "<blueprint.json>"
   ```
2. Delegate browser execution to the `browser` subagent (`Model: "flash"`).
3. **Auth gate**: `https://quiz.com/edit/new/` renders the initial *Add Slide* picker without redirecting, but adding/editing slides, clicking **Done**, or opening **Settings** while signed out either redirects back to `https://quiz.com/` or crashes (`TypeError: Cannot read properties of null (reading 'name')`).
   - If unauthenticated, leave the browser subagent idle on the sign-in modal, ask the user to sign in (`Continue with Google` / `Sign in` / `Create account`), then resume via `send_message`.
4. **Editor ordering rule**:
   - Always add **Slide 1** *before* opening **Settings** on a brand-new quiz.
   - To restructure an existing quiz into rounds while keeping its URL and cover image intact, append the new slides in exact `1..N` order first, then delete the old leftover slides (avoids fragile drag-reordering).
5. **Staging local uploads**: Copy any cover image, round banner, or map image into `<Artifact Directory Path>/browser_sandbox/uploads/<filename>` and pass the bare `<filename>` to the browser subagent. A reusable unlabeled Vietnam map is bundled at [vietnam-map.png](./resources/vietnam-map.png) (coordinates in [vietnam-map-coords.md](./references/vietnam-map-coords.md)).

## 2. Hard Platform Limits & Voice Sync

Respect Quiz.com input `maxlength` limits strictly so text is never silently truncated:

| Field | Max Length | Recommended Target |
|---|---|---|
| Question | `120` chars | **45–85 chars** (critical for TTS sync) |
| Answer option / Accepted answer | `75` chars | <= 75 chars |
| Quiz name (Settings) | `75` chars | <= 75 chars |
| Description / Info slide Text | `250` chars | <= 250 chars |

- **Vietnamese TTS sync workaround**: Quiz.com plays a hardcoded progressive typewriter animation on the question `<h1>` while `Vietnamese (Linh)` TTS starts immediately, and exposes **no** toggle or speed slider for text/voice speed. Keeping questions punchy (45–85 chars) cuts reveal lag so text finishes alongside the voice-over.
- **Voice configuration is per-slide** (Settings has no global voice option):
  - Set **Settings -> Question language** to `Vietnamese` (`vi`).
  - On **every** question slide, switch both **Question voice** and **Answer voice** from default `English (Charles)` to **`Vietnamese (Linh)`**.
  - On **every** `Info slide`, switch **Question voice** to **`Vietnamese (Linh)`** (or `No voice`).

## 3. Slide Types & Boost Paywall Workarounds

- **Free types**:
  - `Buttons` (single choice): Use for visually ambiguous objects or fine-grained recall, with **3 same-category distractors** (e.g., 4 drugs ending in `-in/-mycin`, 4 same-era composers/authors, 4 metal alloys).
  - `Checkboxes` (multi-select) & `Reorder` (geographic/chronological sequences, e.g., South-to-North border gates).
  - `Type answer`: Best for iconic, fast-recall targets (songs, manga, games, landmarks). Click **Add other accepted answer** to bundle **acronyms** (`BTBT` / `Bạn tốt bạn tồi`), **bilingual names** (`Dragon Ball` / `7 viên ngọc rồng`), **symbols/colloquials** (`@` / `A còng`, `Dream` / `Dream thái`), **prefix variants** (`Sữa Vinamilk` / `Vinamilk`), and **unaccented Vietnamese** (no built-in accent-insensitive or fuzzy-match toggle exists). Avoid `Type answer` for indirect associations (e.g., promo toy -> brand); use `Buttons` instead.
  - `Range`: Set tight min/max bounds (`Min. value`, `Max. value`), `Correct value`, explicit **unit** (`ngày`, `cạnh`, `km`, `câu`), and uncheck **Require exact answer for points** for proximity scoring (or leave checked for hardcore exact recall).
  - `Pinpoint`: Free alternative to `Location ⚡`. Upload an unlabeled map/photo (e.g., [vietnam-map.png](./resources/vietnam-map.png)); zoom out (~12x for tall portrait maps) and encircle/pin the target region cleanly.
  - `Info slide`: Supports `Upload` image or **YouTube video**, `250`-char text, `Vietnamese (Linh)` voice, and timers (`1s`, `3s`, `6s`, `12s`, `30s`). Great for Rules, Round Divider banners, YouTube-backed `(No text)` stinger breaks, and celebratory outros.
- **Boost-gated (`⚡`, paid plan)**: `Location ⚡` (Google Maps), `Street View ⚡` (panoramas), and `Generate with AI ⚡`. Never trigger paid trials; use `Pinpoint` + uploaded/Unsplash images instead.

## 4. Multimedia Rules (YouTube, GIFs, Clues & Framing)

- **Music guessing (`Add media -> Youtube`)**:
  - Direct MP3/audio upload is not supported. Quiz.com embeds `youtube-nocookie.com` with top title bar cropped out and hover blocked during Play/Preview.
  - **Always test each candidate YouTube URL** inside the Youtube modal to verify embedding is enabled (`Add` and `Start time` slider active).
  - Set **Start time** past intro title cards and before title-revealing chorus lines; check **Duration** (e.g., `25 s`); set slide **Time** to **`Long time (45s)`** so the default `20s` timer does not cut off a `25s` clip.
  - Put full track/MV credits (`ARTIST - SONG [OFFICIAL MUSIC VIDEO]`) in the **Fun fact** slot consistently across all music slides.
- **Image tricks within the 1-media-slot limit**:
  - **Progressive reveal**: Set the media **Reveal effect** dropdown to `12 random squares` (`grid3x4`) or `12/48 sequential squares`.
  - **Crop & zoom spoiler removal**: Use Quiz.com's built-in crop/zoom controls (up to `2.0x`) to crop out packaging text/brand logos or isolate a detail.
  - **Multi-clue PNGs & GIFs**: Composite multi-clue text cards (`Dữ kiện`) or multi-image association collages into a single uploaded PNG; upload animated GIFs for motion/science questions and use **GIPHY** covers for playful engagement.

## 5. Multi-Round Structure, Difficulty Curves & 30-Minute Pacing

Quiz.com exposes 5 question timer presets (`5s`, `10s`, `20s`, `45s`, `1m20s`) and no global host timer multiplier.

- **Showrunner pacing patterns**:
  - **Multi-round / Stage show**: Use `Info slide`s to brief exact round rules & timer shifts (e.g., `10s` warm-up stage -> `20s`/`45s` deep stage), tag mixed prompts with clear prefixes like `(Ảnh)`, `(Dữ kiện)`, `(Đồ vật)`, `(KHTN)`, `(KHXH)`, and finish with a multi-part boss set (`20.1 / 20.2 / 20.3`).
  - **Thematic chapters**: Group questions into clear chapters with templated prompts (reduces cognitive friction on 25–30 slide quizzes).
  - **Deliberate difficulty gradient**: Either escalate across rounds or sort monotonically hardest-to-easiest (`15% -> 92%` ending on crowd-pleaser hits).
- **For a ~30-minute live mini-game**, target **~29 slides**:
  - `1` Intro/Rules `Info slide` (`Extra long time (30s)`)
  - `4` Round banner `Info slides` (`Long time (12s)`)
  - `24` Question slides: ~14 at `Long time (45s)` (music clips, map `Pinpoint`, `Reorder`, `Type answer`, `Checkboxes`, `Range`) + ~10 at `Normal time (20s)` (fast `Buttons` / `Type answer`).

## 6. Save & Verification Checklist

1. Click **Done** in the top bar and inspect the public/preview page `https://quiz.com/<id>/`.
2. Confirm exact slide count, `Vietnamese` language badge, cover thumbnail, zero `!` validation badges, and zero truncated questions.
3. Remind the user:
   - New quizzes default to `Private`; switch **Settings -> Visibility** to **Unlisted** before sharing with players.
   - Play audio/YouTube quizzes in an external browser (Chrome/Edge) if an embedded Electron webview hits audio-state tab errors.
