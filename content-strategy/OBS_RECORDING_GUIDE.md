# OBS Recording Guide — NtuBuilds (Faceless + AI Voice)

> **System:** Debian 12.11, KDE/Wayland, i3-10110U, Intel UHD, 1920x1080 single monitor
> **OBS:** 29.0.2, PipeWire capture, VAAPI H264 encoding
> **Voice:** AI-cloned voice via VoxCPM (your sampled voice)
> **Format:** Faceless — screen recordings + AI narration + text overlays + music

---

## PRODUCTION MODEL

NtuBuilds is a **faceless coding channel**. No webcam. No face on screen.

The workflow is:

1. **Write** the script (per episode in `youtube/scripts/`)
2. **Generate** the AI voiceover from the script using VoxCPM
3. **Record** screen footage (code, terminal, browser, diagrams) in OBS
4. **Assemble** in Kdenlive: voiceover audio + screen footage + text overlays + music
5. **Export** and upload

This model means:

- No camera setup, no lighting, no appearance anxiety
- Record screen footage at any time — no need for "good energy" days
- Re-generate voiceover if the script changes (zero re-recording cost)
- Consistent voice quality every time (no throat fatigue, no mic issues)
- Batch screen recordings across multiple episodes in one session

---

## OBS SCENE SETUP

Create Scene Collection: `NtuBuilds`

You need **2 scenes** (no webcam scenes):

### Scene 1 — VS Code (Primary Coding Scene)

| Source                    | Settings                                               |
| ------------------------- | ------------------------------------------------------ |
| Window Capture (PipeWire) | Target: VS Code window                                 |
| Image                     | NtuBuilds logo watermark, top-left, small, 30% opacity |

- This is your main scene for 80% of footage
- VS Code should be in **Zen Mode** or with sidebar collapsed for maximum code visibility
- Font size: **18px minimum** (viewers watch on phones)
- Theme: Dark (consistent brand look)

### Scene 2 — Browser / Terminal / App Demo

| Source                    | Settings                           |
| ------------------------- | ---------------------------------- |
| Window Capture (PipeWire) | Target: Browser or Terminal window |
| Image                     | NtuBuilds logo watermark (same)    |

- Used for: app running in browser, Docker logs, test output, diagrams in browser
- Switch the PipeWire target window as needed during recording

> **No webcam scene.** If you ever do a rare face reveal (announcement video), add a temporary V4L2 scene that day. Don't keep it in the default collection.

---

## OBS OUTPUT SETTINGS

```
Settings → Output → Recording:
  Recording format:    MKV  (remux to MP4 after — crash-safe)
  Encoder:             FFMPEG VAAPI (hardware H264)
  Rate Control:        CQP
  CQ Level:            20  (good quality, manageable file size)
  Keyframe Interval:   2

Settings → Video:
  Base Resolution:     1920x1080
  Output Resolution:   1920x1080
  FPS:                 30
  Downscale Filter:    Lanczos

Settings → Audio:
  Sample Rate:         48 kHz
  Desktop Audio:       Default (captures terminal sounds if needed)
  Mic/Aux:             DISABLED (voice is added in post from VoxCPM)
```

> **No mic needed during recording.** All narration comes from the AI voice in post-production. Desktop Audio captures keyboard sounds if you want ASMR-style typing (optional — can be muted in Kdenlive).

---

## AI VOICE WORKFLOW (VoxCPM)

### Voice Sample Setup (One-Time)

1. Record 3-5 minutes of your natural speaking voice reading varied content
2. Process through VoxCPM to create your voice model
3. Save the model — this is your channel voice going forward

### Per-Episode Voice Generation

```
1. Finalize the script in youtube/scripts/XX-EPISODE_NAME.md
2. Break the script into narration blocks (one per logical section)
3. Generate each block as a separate .wav file via VoxCPM
4. Name files: episode-XX-section-01.wav, episode-XX-section-02.wav, etc.
5. Listen to each — regenerate any that sound unnatural
6. Store in: ~/projects/ntubuilds-media/voice/episode-XX/
```

### Quality Checklist for AI Voice

- [ ] Pacing sounds natural (not too fast, not robotic)
- [ ] Technical terms pronounced correctly (Meteor, PostgreSQL, Docker, DDD)
- [ ] Emphasis on key words matches the intent
- [ ] No artifacts or glitches in the audio
- [ ] Consistent tone across sections (re-generate outliers)

---

## SCREEN RECORDING WORKFLOW

### Pre-Recording Checklist

- [ ] Close ALL windows except the one being captured
- [ ] Disable notifications: `dbus-send --session --dest=org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.Notifications.Inhibit`
- [ ] Close personal browser tabs, email, banking, social DMs
- [ ] Terminal: run `clear` before recording
- [ ] VS Code: Zen Mode ON, font 18px+, dark theme
- [ ] OBS: confirm PipeWire Window Capture shows only the target window
- [ ] Do a 5-second test recording — play it back

### Recording Strategy for Faceless Videos

Since there's no voice to sync during recording, you have two approaches:

**Approach A — Silent Screen Recording (Recommended)**

Record screen footage in silence. The AI voice is laid over it in Kdenlive.

- Record natural typing and navigation
- Pause between code sections (these become cut points in editing)
- Record 2-3x more footage than you need — you'll trim in post
- Name files: `ep-XX-coding-01.mkv`, `ep-XX-terminal-01.mkv`, `ep-XX-demo-01.mkv`

**Approach B — Voice-Guided Recording**

Play the AI voice through headphones while recording screen. Move your cursor and type in sync with the narration.

- More polished result but harder to execute
- Used for polished demos where cursor movement matters
- Reserve for key moments, not full episodes

### What to Record Per Episode

| Footage Type  | What                               | Duration                | Examples                                      |
| ------------- | ---------------------------------- | ----------------------- | --------------------------------------------- |
| **Coding**    | Writing/editing code in VS Code    | 2-5 min raw per section | Entity classes, use cases, tests              |
| **Terminal**  | Running commands, seeing output    | 30-60 sec per clip      | `meteor run`, `docker compose up`, `npm test` |
| **App Demo**  | Browser showing the running app    | 1-2 min per feature     | Adding items, dashboard, scanning             |
| **Diagrams**  | Architecture diagrams in browser   | 30-60 sec per diagram   | Excalidraw, draw.io, Mermaid renders          |
| **File Tree** | VS Code explorer showing structure | 15-30 sec               | Clean Architecture folder layout              |
| **Bad Code**  | Messy code example for contrast    | 30 sec                  | Spaghetti file, God class                     |

---

## TRAILER RECORDING PLAN

The trailer ("Why 99% of Codebases Rot") is **entirely screen footage + AI voice + text overlays + music**. No face.

### Trailer Footage Segments

Record each as a separate file:

#### Segment 1: B-Roll Footage

> **File prefix:** `trailer-broll-`

Record 30-60 seconds of each (you'll use 3-5 second clips):

1. `trailer-broll-spaghetti.mkv` — Scrolling through a messy single-file codebase (find one on GitHub or mock it)
2. `trailer-broll-clean-structure.mkv` — VS Code with `src/domain/`, `src/application/`, `src/infrastructure/` expanded
3. `trailer-broll-app-demo.mkv` — Browser showing ShelfLife running (add item, dashboard, scan receipt)
4. `trailer-broll-docker.mkv` — Terminal showing `docker compose up` with healthy logs
5. `trailer-broll-tests.mkv` — Terminal showing green test output
6. `trailer-broll-typing.mkv` — Typing a use case class or entity, smooth natural speed
7. `trailer-broll-deploy.mkv` — Terminal showing deploy script running + Cloud Run URL

> **Mock it if ShelfLife code doesn't exist yet.** Create a temp VS Code workspace with the right folder structure (empty files are fine). Fake terminal output with `echo` commands. The viewer sees 3-second clips — visual impression matters, not real functionality.

#### Segment 2: Diagram/Architecture Footage

> **File prefix:** `trailer-diagram-`

1. `trailer-diagram-layers.mkv` — Browser showing Clean Architecture layer diagram (Excalidraw)
2. `trailer-diagram-domain.mkv` — ShelfLife domain model diagram
3. `trailer-diagram-3stacks.mkv` — Diagram showing same domain layer across Meteor/Mobile/Express

### Trailer Voice Generation

Generate AI voice for each script section:

```
trailer-voice-01-coldopen.wav    — "I've seen it happen..." through "one percent"
trailer-voice-02-credibility.wav — "This is NtuBuilds..." through "deployment"
trailer-voice-03-pitch.wav      — "This channel is about..." through "alongside me"
trailer-voice-04-hook.wav       — "Here's what makes..." through "skills that expire"
trailer-voice-05-cta.wav        — "If you're tired..." through "I'll see you there"
```

### Trailer Assembly (Kdenlive)

```
Timeline:
├── Audio Track 1: AI voiceover sections (laid end-to-end)
├── Audio Track 2: Background music (lo-fi/ambient, -20dB, continuous)
├── Video Track 1: Screen footage (cut to match voiceover sections)
├── Video Track 2: Text overlays (key terms, topic list, CTA)
└── Video Track 3: Transitions + branded intro/outro slate

Assembly order:
1. Import all voice files → lay on Audio Track 1 in order
2. Listen through once — note where visual cuts should happen
3. Drop matching screen footage on Video Track 1, cut to voice timing
4. Add text overlays: "SOLID", "DDD", "Clean Architecture", "Docker", "3 Stacks"
5. Add branded intro slate (3 sec) and end card (5 sec with subscribe)
6. Add background music — lo-fi, -20dB, fade in after intro, fade out at CTA
7. Export: H264, 1080p, 30fps, Quality 70-75%
```

---

## REGULAR EPISODE PRODUCTION WORKFLOW

### Step 1: Script (30-60 min)

Write the episode script in `youtube/scripts/XX-EPISODE_NAME.md`.
Structure:

```markdown
# Episode Title

## Narration Blocks

### Block 1: Introduction (0:00-0:30)

[Script text — what the AI voice will say]

> SCREEN: [What should be on screen during this block]

### Block 2: Concept Explanation (0:30-2:00)

[Script text]

> SCREEN: [What should be on screen]

### Block 3: Live Coding (2:00-8:00)

[Script text]

> SCREEN: [What code to write/show]

... etc
```

### Step 2: Voice Generation (15-30 min)

Generate AI voice for each narration block. Name: `ep-XX-block-01.wav`, etc.

### Step 3: Screen Recording (30-60 min)

Record all screen footage per the script's `> SCREEN:` directives.
Play voice through headphones if using Approach B.
Name: `ep-XX-coding-01.mkv`, `ep-XX-terminal-01.mkv`, etc.

### Step 4: Assembly in Kdenlive (60-120 min)

```
1. Import voice files → Audio Track 1
2. Import screen recordings → Video Track 1
3. Cut screen footage to match voice timing
4. Add text overlays for key terms / section titles
5. Add chapter markers in description
6. Add background music (coding sections only, -20dB)
7. Add branded intro (3 sec) + end card (5 sec)
8. Export
```

### Step 5: Publish

Upload → add description, tags, timestamps, end screen, cards.

---

## TEXT OVERLAY STYLE GUIDE

Since there's no face on screen, text overlays do the work of "personality":

| Element             | Style                                                                                         |
| ------------------- | --------------------------------------------------------------------------------------------- |
| **Section title**   | Large (72pt), center screen, bold sans-serif, white on dark semi-transparent bar, fade in/out |
| **Key term**        | Medium (48pt), lower-third, bold, colour-coded (green = good, red = bad, yellow = concept)    |
| **Code annotation** | Small (28pt), positioned near the relevant code, white with drop shadow                       |
| **Callout box**     | Semi-transparent dark box with icon + text, positioned to not cover code                      |
| **Episode title**   | Persistent small text, top-right corner, 30% opacity                                          |

Font: **Inter Bold** or **JetBrains Mono Bold** (for code-related text)

---

## THUMBNAIL STRATEGY (Faceless)

No face = thumbnails rely entirely on visual design.

**Template:**

- Left half: Code screenshot (messy = red tint, clean = green tint)
- Right half: Bold text (max 5 words)
- NtuBuilds logo small in corner
- Consistent color scheme: dark background, high-contrast text
- Use Canva or GIMP

**Title text examples:**

- "99% of Code ROTS"
- "Docker: You're Doing It WRONG"
- "Clean Architecture in 20 MIN"

---

## PRODUCTION SCHEDULE (Per Episode)

```
Total time per episode: 3-5 hours

Day 1 (or session 1):
  1. Write/refine script (30-60 min)
  2. Generate AI voiceover (15-30 min)
  3. Record screen footage (30-60 min)

Day 2 (or session 2):
  4. Assembly in Kdenlive (60-120 min)
  5. Review, fix, export (30 min)
  6. Upload + metadata (15 min)
```

---

## PRIVACY RULES

| Content                         | Visibility | Rule                                                                             |
| ------------------------------- | ---------- | -------------------------------------------------------------------------------- |
| `~/projects/ntubuilds/`         | PRIVATE    | Never open in a captured window. Contains monetization plans, scripts, strategy. |
| `~/projects/shelflife-meteor/`  | PUBLIC     | Safe to show on screen. Code-only project.                                       |
| `~/projects/shelflife-mobile/`  | PUBLIC     | Safe to show on screen.                                                          |
| `~/projects/shelflife-express/` | PUBLIC     | Safe to show on screen.                                                          |
| Browser tabs                    | CHECK      | Close personal email, banking, social media DMs before recording.                |
| Terminal history                | CHECK      | Run `clear` before recording terminal. Avoid commands that reveal private paths. |
| OBS Window Capture              | SAFE       | PipeWire Window Capture only shows the selected window.                          |

> **Key insight:** PipeWire Window Capture is your firewall. As long as you capture specific windows (not the full desktop), private content in other windows is never recorded.
