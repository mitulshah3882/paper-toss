# Paper Toss

A native iOS clone of the 2008 Backflip Studios classic — flick a crumpled
paper ball into a trash can while the fan tries to ruin your day. Built in
pure Swift + SpriteKit, no third-party dependencies, all art and sound
generated at runtime.

Features:

- 8 themes: office, bathroom, basement, airport, pub, street, storage, rooftop.
- 3 distance tiers: short, medium, long.
- Wind (0–10 mph, left/right) that visibly curves the ball's flight.
- Streak scoring with per-theme + per-tier best persisted locally.
- Runtime tone-synthesized SFX (AVAudioEngine) and haptic feedback.

---

## Install on your iPhone (free Apple ID, ~3 minutes the first time)

### One-time per Mac

1. Open Xcode at least once and accept any prompts.
2. In Xcode → Settings → Accounts → `+` → Apple ID → sign in with your Apple ID.
   This creates a free "Personal Team" for signing.

### One-time per iPhone

1. Plug your iPhone into the Mac with a USB-C / Lightning cable.
2. Unlock the phone and tap **Trust This Computer** when prompted.
3. Open `PaperToss.xcodeproj` in Xcode.
4. In the project editor (click the `PaperToss` project at the top of the
   file navigator) → `Signing & Capabilities` tab → set **Team** to
   "Your Name (Personal Team)". Xcode will auto-generate a provisioning
   profile.
5. In the top toolbar, click the device/destination dropdown (currently says
   something like "iPhone 16 Pro" or "Any iOS Device") and select your
   connected iPhone.
6. Press **⌘R** (or click the ▶ Run button). Xcode will build, sign, install,
   and launch the app.
7. The first launch will fail with *"Untrusted Developer"*. On the iPhone:
   - Settings → General → VPN & Device Management
   - Tap your Apple ID entry
   - Tap **Trust** for this developer
   - Relaunch the app from the home screen (or press ⌘R again in Xcode).

### Re-signing (every ~7 days)

Free Apple ID provisioning profiles expire after 7 days. To extend:

1. Plug the iPhone in.
2. Open the project in Xcode.
3. Press **⌘R**.
4. Done — the app is re-signed for another 7 days.

That's it. No Apple Developer Program needed. If you want the
year-long signing instead, enroll at developer.apple.com ($99/year) and
select the paid team in step 4 above.

---

## How to play

1. Tap a theme tile on the menu.
2. Use the **SHORT / MEDIUM / LONG** buttons to change trash-can distance.
3. Tap **MENU** (top right in-game) to go back.
4. **Swipe up** from anywhere on the screen to throw. The harder you flick,
   the farther the paper goes.
5. Watch the wind indicator at the top — the fan will push the paper
   sideways during flight.
6. Make: streak goes up, ding + haptic. Miss: streak resets, thud.
7. Your best streak per theme+distance is saved automatically.

---

## Tuning the feel

All physics constants live in
[`PaperToss/Gameplay/GameTuning.swift`](PaperToss/Gameplay/GameTuning.swift).
Open it, tweak, rebuild. Common adjustments:

- `gravity` — more negative = ball falls faster / flatter arcs.
- `impulseScalar` — higher = same flick throws farther.
- `windScalar` — higher = wind affects the ball more per mph.
- `upwardBias` — >1.0 compensates for users under-throwing vertically.
- `ballLinearDamping` — higher = more air resistance (paper-like).

Touch one number at a time.

---

## Project layout

```
PaperToss/
├── App/                       # Bootstrap (AppDelegate, GameViewController)
├── Scenes/                    # MenuScene, GameScene
├── Nodes/                     # Visual nodes (ball, can, fan, background, HUD)
├── Gameplay/                  # Theme, scoring, physics config, input, tuning
├── Audio/                     # SoundManager (runtime tone synthesis)
└── Assets.xcassets/           # AppIcon only — everything else is drawn in code
```

## Regenerating the app icon

```
swift Scripts/generate_icon.swift
```

Writes `PaperToss/Assets.xcassets/AppIcon.appiconset/icon_1024.png` using
CoreGraphics. Edit the script if you want to change it.

---

## Troubleshooting

- **"xcodebuild: error: tool 'xcodebuild' requires Xcode"** — run
  `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`.
- **"iOS X.Y is not installed"** — run `xcodebuild -downloadPlatform iOS`
  (~5–10 GB download).
- **"Failed to load plug-in IDESimulatorFoundation"** —
  `sudo xcodebuild -runFirstLaunch`.
- **"Untrusted Developer" on iPhone** — Settings → General → VPN & Device
  Management → Trust your Apple ID entry.
- **App launches then quits immediately** — usually the provisioning profile
  expired. Re-run ⌘R from Xcode with the phone plugged in.
- **No sound** — the simulator's audio output is the Mac's. On an actual
  iPhone, make sure silent mode is off (the app's audio category is
  `ambient`, so silent mode mutes it).
