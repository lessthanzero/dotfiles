# ProtoArc XK01 Plus

Last updated: 2026-11-04

The keyboard-specific setup and portable configuration live in `~/Developer/Android/android-user/arc-keyboard/`.

The keyboard is verified on macOS as ProtoArc XK01 Plus BLE HID (`3554:F605` / decimal `13652:62981`). Karabiner-Elements scopes Caps Lock → F5 to this keyboard only. The MacBook built-in keyboard and the wired Epomaker TH80 Pro keep native Caps Lock. That Caps asymmetry is intentional — do not copy the F5 remap onto other boards.

## Language (host-level, all keyboards)

macOS input sources (shared by ProtoArc, Epomaker, and built-in):

1. **English - Ilya Birman Typography**
2. **Russian - Ilya Birman Typography**

Apple **British** is not enabled (three-source switching was unreliable). Toggle with **Control–Option–Space**. **Control–Space is Spotlight** — not layout. Next-source hotkey 61 stays disabled.

Birman English is US-style for `@` `"` `#` vs UK keycaps; `£` is typically Option–4. Accept that trade-off for Birman typography, or revisit — do not re-add a third layout.

Fedora: add layouts in KDE System Settings → Keyboard → Layouts; verified next-layout shortcut Meta–Alt–K. Fedora currently may only have US until configured.

## Bluetooth channels

Orange channel keys are the keyboard’s own host slots (not host-remappable). Recommended: channel 1 MacBook, channel 2 Fedora. Select channel, hold orange key 3–5 s until rapid flash, then pair. Short press switches. Confirm on hardware if not yet done.

## Related

- Portable rule: `~/Developer/Android/android-user/arc-keyboard/macos/karabiner/arc-keyboard.json`
- Live Karabiner: `~/.config/karabiner/karabiner.json` (machine state; back up before edits)
- Vault: `ops/ProtoArc XK01 Plus.md`, `ops/macos-input-sources.md`
