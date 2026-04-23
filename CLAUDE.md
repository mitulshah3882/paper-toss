# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A native iOS clone of the 2008 Backflip Studios game *Paper Toss*. Pure Swift + SpriteKit, zero third-party dependencies, all art drawn at runtime, all audio synthesized at runtime. The target user is the repo owner running it on their personal iPhone via free Apple ID signing; installation steps are in [README.md](README.md).

## Build & run

Everything below assumes `xcode-select -p` points at `/Applications/Xcode.app/Contents/Developer`.

```bash
# Build for simulator (no code signing — fast iteration loop).
xcodebuild -project PaperToss.xcodeproj \
  -scheme PaperToss \
  -destination 'generic/platform=iOS Simulator' \
  -sdk iphonesimulator -configuration Debug \
  CODE_SIGNING_ALLOWED=NO build

# Install + launch on booted simulator (boot one first with `xcrun simctl boot "iPhone 16 Pro"`).
APP=$(find ~/Library/Developer/Xcode/DerivedData/PaperToss-*/Build/Products/Debug-iphonesimulator \
  -name "PaperToss.app" -maxdepth 2 | head -1)
xcrun simctl install booted "$APP"
xcrun simctl launch booted com.mitulshah.papertoss

# Screenshot for visual verification.
xcrun simctl io booted screenshot /tmp/papertoss.png

# Capture runtime logs (stdout/stderr from `print()` calls).
xcrun simctl launch --console-pty booted com.mitulshah.papertoss
```

**To launch directly into a specific `GameScene` (skip menu)** — useful for iterating on in-game visuals without tapping through menu each rebuild:

```bash
xcodebuild ... OTHER_SWIFT_FLAGS='$(inherited) -DDEBUG_FORCE_GAME' build
```

Then edit the `#if DEBUG_FORCE_GAME` branch in [GameViewController.swift](PaperToss/App/GameViewController.swift) to pick the theme/tier. Remember to remove the flag before shipping.

There are no tests. There is no lint config.

## Regenerating the app icon

```bash
swift Scripts/generate_icon.swift
```

Writes `PaperToss/Assets.xcassets/AppIcon.appiconset/icon_1024.png` via CoreGraphics (no UIKit — it runs from the macOS CLI). Commit the resulting PNG.

## Architecture — the non-obvious parts

### Hand-authored Xcode project

`PaperToss.xcodeproj/project.pbxproj` is **hand-authored plain text** with systematic UUIDs (`F…AA` = file refs, `B…AA` = build files, `G…FF` = groups, `DD…DD` = target, etc.). This avoids a Ruby/XcodeGen dependency. **Do not let Xcode "fix" or regenerate the project** — Xcode will rewrite every UUID and explode the git diff. When adding a new Swift file:

1. Add the file on disk under `PaperToss/<subfolder>/`.
2. Manually add a `PBXFileReference` entry and a `PBXBuildFile` entry to the pbxproj, following the existing pattern (pick unused UUIDs).
3. Add the file-ref to the appropriate `PBXGroup.children` array.
4. Add the build-file to the `Sources` phase's `files` array.
5. Rebuild via `xcodebuild` to verify.

Same shared scheme lives at `PaperToss.xcodeproj/xcshareddata/xcschemes/PaperToss.xcscheme` — referenced by `BlueprintIdentifier = "DD00000000000000000000DD"` (the target UUID). If you ever change the target UUID, update the scheme too.

### Zero-asset policy

All visuals are drawn at runtime from `SKShapeNode` / `SKSpriteNode(color:)` / `UIGraphicsImageRenderer` gradients. All audio is sample-by-sample synthesis via `AVAudioEngine` + `AVAudioSourceNode` (see [SoundManager.swift](PaperToss/Audio/SoundManager.swift)). The only binary asset is the app icon. **Do not add image or audio files** to Assets.xcassets — if a visual needs to change, change the drawing code in [Nodes/](PaperToss/Nodes/).

### Scene flow

`AppDelegate` → `GameViewController` (hosts `SKView`) → `MenuScene` → `GameScene(theme:tier:)` → (tap MENU) → back to `MenuScene`. Only two scenes. No game-over scene — a miss resets the streak and the game continues (matches the original). `GameScene` is re-instantiated per play; it's not reused.

### GameScene owns everything per-run

[GameScene.swift](PaperToss/Scenes/GameScene.swift) is a single-file state machine (`.ready` / `.airborne` / `.resolving`). It owns:
- Visual nodes from [Nodes/](PaperToss/Nodes/) (`BackgroundNode`, `TrashCanNode`, `FanNode`, `PaperBallNode`, `WindIndicatorNode`)
- Headless controllers from [Gameplay/](PaperToss/Gameplay/) (`WindController`, `ScoreKeeper`, `FlickGestureHandler`)
- `SKPhysicsContactDelegate` implementation
- HUD labels (inline in the scene)

Contact resolution is guarded by `state == .airborne` and a `hasScoredThisThrow` flag — without this, a ball bouncing off the floor after a make would fire a spurious miss. Any new contact logic must respect these guards.

### Wind is applied in `update(_:)`, NOT via `SKFieldNode`

`SKFieldNode.linearGravityField(withVector:)` has an **immutable** vector — you can't change it after creation. The original design used one, but we switched to applying `ball.physicsBody?.applyForce(...)` every frame while the ball is airborne. See `GameScene.update(_:)`. If you're tempted to reintroduce `SKFieldNode`, you'd need to destroy + recreate it on each wind roll — not worth it.

### Make detection requires downward velocity

`TrashCanNode` has a thin horizontal "opening sensor" physics body at rim height with `contactTestBitMask = ball`. In `GameScene.didBegin`, a make is only recorded when the ball contacts it while `velocity.dy < -20`. Without the downward-velocity guard, arcing throws that graze the top of the can counted as makes. Preserve this check.

### All physics/tuning constants in one file

[GameTuning.swift](PaperToss/Gameplay/GameTuning.swift) is the single source of truth for gravity, ball mass/damping, flick clamp ranges, impulse scalar, wind scalar, upward bias, respawn delay, and trash-can/fan sizes. When the user asks to tune feel, change a constant here — don't sprinkle magic numbers into scene/node files.

### Score persistence key scheme

`ScoreKeeper` stores best streak in `UserDefaults` under `"PaperToss.best.<theme>.<tier>"`. Menu shows the best for the currently-selected tier across all themes. If you change this key, the user's existing best streaks disappear (no migration code, no Game Center).

### Deployment target / orientation

iOS 16+, portrait only (locked in both [Info.plist](PaperToss/Info.plist) and pbxproj `INFOPLIST_KEY_UISupportedInterfaceOrientations_*`). Don't add landscape support without updating all three places — and all scene layouts assume portrait aspect.

### Bundle ID is hardcoded

`com.mitulshah.papertoss` appears in the pbxproj (both Debug and Release `PRODUCT_BUNDLE_IDENTIFIER`). Free-tier signing will reject a duplicate bundle ID already used by another dev Apple ID on the same phone. If needed, change both occurrences together.

## Git discipline

The repo owner has a standing rule: **do not `git add`, `git commit`, or `git push` unless explicitly asked**. This is from their personal `~/.claude/CLAUDE.md`. Make changes freely, but let them run git operations themselves.
