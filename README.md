# 🎾 Tennis Scoring

Pro on-court tennis scoreboard built with Flutter for Android, iOS, and Web.

## Features
- **Fast Setup with Smart Defaults:** Enter player names and start immediately (`1 Set`, `6 Games`, `Deuce`, `7-pt Tie-break`), or tap any individual row to customize:
  - **Sets:** `1 Set`, `Best of 3`, `Best of 5`, or standalone **Super Tie-break** (`10` / `7` pts)
  - **Deuce Rule:** `Deuce (Advantage)` or **Deciding Point (No-Ad at 40–40)**
  - **Games per Set:** `4`, `6`, or `9` games
  - **Flexible Tie-breaks:** `7` or `10` pts, starting at `3-3`/`4-4`, `5-5`/`6-6`, or `8-8`/`9-9`
  - **Deciding Final Set:** `Super Tie-break (10)`, `Tie-break (7)`, or `Full Set`
  - **Singles & Doubles**
- **Official ITF On-Court Rules:** Automatic serve indicator, tie-break serve rotation, **Change Ends** reminders, and live callouts (`Match Point`, `Set Point`, `Deciding Point`, `Break Point`, `Super Tie-break`).
- **Simple by Default + Optional Pro Stats:** Clean two-button scoring by default; optional Pro mode adds one-tap per-player `Winner` & `Unforced Error`, `Ace`, smart `Fault -> 2nd Serve -> Double Fault`, and `1st Serve %`.
- **Optional English Voice Umpire:** Announces live scores aloud like a chair umpire.
- **Bilingual (English & العربية), 100% Offline, Auto-Save, Unlimited Undo/Redo, Match History & Score Sharing.**

## Privacy Policy
[View Privacy Policy](https://drahmedsamra.github.io/tennis_scoring/privacy-policy.html)

## Development
```bash
flutter pub get
dart analyze --fatal-infos
flutter test
```
