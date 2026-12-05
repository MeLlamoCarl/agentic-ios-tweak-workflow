# Testing on the device with `aic` (AgenticiDeviceControl)

`aic` runs on the device as root. Coordinates are **UI points in the current orientation**, exactly
the pixel space of a default screenshot, so a position read off the image is the one to tap.

```bash
H=<device_user>@<device_host>
ssh $H 'aic info'                                   # orientation, frontmostApp, locked (JSON)
ssh $H 'aic screenshot /tmp/s.jpg' && scp -q $H:/tmp/s.jpg <scratch>/s.jpg
ssh $H 'aic tap 766 368; sleep .4; aic screenshot /tmp/s.jpg'
```

| Command | Use |
| --- | --- |
| `aic screenshot [f.jpg\|f.png] [--full] [--native]` | Capture in points (`--full`: native pixels, `--native`: no rotation). `.jpg` is lighter. |
| `aic tap X Y` · `doubletap X Y` · `longpress X Y [s]` | Touches. |
| `aic swipe X1 Y1 X2 Y2 [s]` · `drag X1 Y1 X2 Y2 [s] [hold]` | Swipe / hold then move. |
| `aic type "text"` · `aic key cmd+a backspace` | Keyboard (non-ASCII text is pasted). |
| `aic button home\|lock\|volup\|voldown\|mute` | `home` also wakes the screen. |
| `aic open <bundle id\|url>` | `com.apple.Preferences`, `prefs:root=General`, `sileo://package/<id>`. |
| `aic respring [url]` | Respring without locking, then open `url`. |

## Lessons

- **Look at every screenshot** before the next touch. Wait 1–1.5 s after animations.
- Downscale big captures on the Mac before reading them: `sips -Z 700 s.jpg`.
- `"locked": true` → do not try to unlock (never type a passcode). `aic button home` wakes the
  screen; ask the user to unlock. The passcode screen captures as black (iOS protects it).
- On-device zsh does not word-split `$var`: write each `aic tap X Y` out in full instead of looping
  over `"x y"` strings.
- Keep taps ~20 pt away from the bottom edge (home gesture) and the top edge (Notification Center).
- On iPadOS 18, tweak Settings panels are at the bottom of **Settings → General** (right pane);
  `prefs:root=<Name>` opens General, then scroll the right pane with `aic swipe`.
- `aic key cmd+h` does not go home; use `aic button home`.
- After publishing, refresh Sileo from its Sources tab (pull down); `apt-get update` over SSH
  rejects unsigned repos.
- Settings, Sileo and other apps show personal data (names, Wi-Fi names, photos, widgets): crop or
  pick other screens before using captures publicly.
