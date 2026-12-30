# Vietnamese Quiz Design Patterns & Host Playbook

Field-tested patterns synthesized from live Quiz.com builds and top-rated Vietnamese community quizzes (`RapV #1 Test`, `Rung chuông vàng (Bộ 20)`, `Vé về tuổi thơ #1`).

---

## 1. Blueprint Archetypes

| Archetype | Ideal Slide Count | Timer Mix | Best For |
|---|---|---|---|
| **4-Round Show** *(Cầm – Kì – Thi – Họa)* | `29` slides (5 Info + 24 Q) | `30s` rules, `12s` banners, `45s`/`20s` Qs | ~30-minute party/club mini-games |
| **Stage Showdown** *(Rung Chuông Vàng)* | `27` slides (5 Info + 22 Q) | `10s` Stage 1 -> `20s`/`45s` Stage 2 + 3-part finale (`20.1/20.2/20.3`) | Competitive campus/team quizzes |
| **Chapter Nostalgia** *(Vé về tuổi thơ)* | `25–29` slides (grouped by era/item) | `20s` `Buttons` -> fast `Type answer` | High-engagement nostalgia & pop-culture |
| **Rapid Music Gauntlet** *(Rap/V-Pop ID)* | `13–15` slides (`Type answer` + YouTube) | `45s` with `25s` audio cut | Fast 10–15 minute music warm-ups |

---

## 2. Vietnamese `Type answer` Alias Rules

Quiz.com does **not** have a built-in diacritic-insensitive or fuzzy-match toggle on `Type answer`. Bundle aliases systematically using **Add other accepted answer**:

1. **Title case + lowercase + unaccented**: `Thu quyến rũ`, `thu quyến rũ`, `Thu quyen ru`.
2. **Popular acronyms & initials**: `BTBT` + `Bạn tốt bạn tồi`.
3. **Bilingual pairs**: `7 viên ngọc rồng` + `Dragon Ball`.
4. **Symbols & Vietnamese colloquial spellings**: `@` + `A còng`; `Dream` + `Dream thái`.
5. **Prefix / dish-variant forms**: `Phở` + `Phở bò` + `Pho` + `Pho bo`; `Sữa Vinamilk` + `Vinamilk`.
6. **When NOT to use `Type answer`**: If the question asks for an indirect association (e.g., *"Which brand gave away this promo toy?"*), players fail unpredictably (`~26%` accuracy). Use `Buttons` instead.

---

## 3. Hard Distractor Design (`Buttons` & `Checkboxes`)

Avoid joke or out-of-category distractors when building medium/hard rounds:

- **Same-category sets**: Pair 4 antibiotics (`-in`/`-mycin`), 4 Vietnamese folk painting traditions (slip in a foreign one like `Tranh Ukiyo-e`), 4 pentatonic scales (Vietnamese `Hò - Xự - Xang - Xê - Cống` vs Chinese `Cung - Thương - Giác - Chủy - Vũ`), or 4 same-era poets/composers.
- **Keyword camouflage on music titles**: If lyrics mention a keyword (e.g., a university or city name), include that keyword in **all 4** `Buttons` options so players must know the exact official song title.
- **Prompt tags for rapid context switching**: Prefix mixed-topic questions with `(Ảnh)`, `(Dữ kiện)`, `(Đồ vật)`, `(KHTN)`, `(KHXH)` when running multi-subject rounds.

---

## 4. Handling the 1-Media-Slot Limit

Each Quiz.com slide supports one primary media attachment (plus one optional `Fun fact` media). Maximize it with:

- **Multi-clue composite PNGs**: Bake 2–4 text clues (`Dữ kiện`) or an image-association collage into a single PNG before uploading.
- **Crop/zoom framing (`z` up to `2.0x`)**: Crop out packaging labels, titles, or watermarks directly in Quiz.com's image editor.
- **Progressive square reveal**: Use `12 random squares` (`grid3x4`) or `12/48 sequential squares` on food/landmark photos so players compete on early visual recognition.
- **Animated GIFs & GIPHY**: Upload `.gif` files for physics/motion demos, and use GIPHY on the quiz cover for playful appeal.
- **Fun Fact credits**: Put full song/artist credits (`ARTIST - SONG [OFFICIAL MUSIC VIDEO]`) or cultural explanations in the **Fun fact** field.

---

## 5. Host Lobby (`quiz.com/play/<id>/`) Audio & Pacing Settings

Verified host controls on `https://quiz.com/play/<id>/`:

- **Sound balance (critical for Vietnamese TTS + YouTube)**:
  - Keep **Voice** (`0.7–0.8`) and **YouTube** (`0.5–0.7`) above **Music** (`0.25–0.37`) so background lobby music never drowns out `Vietnamese (Linh)` or vocal tracks.
  - Enable **Mute sound on players devices** during live in-person events with a projector/speaker so dozens of phones don't echo out of sync.
- **Gameplay & Safety**:
  - **Team mode**: Toggle on for group/class competitions.
  - **Optimize performance**: Reduces confetti/background animations on low-end devices (note: does *not* disable the hardcoded question typewriter animation).
  - **Only safe player names** & **Hide incorrect type-answers**: Recommended for public/campus events.
- **Visibility before sharing**: Switch **Edit -> Settings -> Visibility** from `Private` to `Unlisted` so players can join without logging in.
- **Desktop webview note**: Play audio/YouTube sessions in Chrome or Edge rather than embedded Electron/app webviews to avoid audio-state tab crashes.
