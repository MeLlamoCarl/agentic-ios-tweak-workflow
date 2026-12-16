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
| `aic record [sec=3] [out.mp4] [--fps 30] [--audio] [--pid PID]` | Hardware H.264 recording (+ optional AAC system/process audio) and FPS/stutter/audio JSON metrics. |
| `aic audio [sec=3] [out.m4a\|out.wav] [--pid PID]` | System-wide or per-PID audio capture via `ATAudioTap` + `AudioQueue` (zero UI indicators) with `peak_dbfs`, `rms_dbfs`, `silence_pct`, `has_audio`, `clipped_samples` JSON. |
| `aic stream start\|stop\|status [--port 8765] [--fps 20] [--quality 0.7]` | Live HTTP MJPEG server (`/` viewer, `/stream` MJPEG, `/frame` fast JPEG, `/metrics` JSON). |
| `aic tap X Y` · `doubletap X Y` · `longpress X Y [s]` | Touches. |
| `aic swipe X1 Y1 X2 Y2 [s]` · `drag X1 Y1 X2 Y2 [s] [hold]` | Swipe / hold then move. |
| `aic gesture <name> [options]` | Predefined multi-touch & system gestures: `control-center`, `notification-center`, `home`, `app-switcher` (`--fingers 3`), `next-app` / `prev-app` (`--fingers 1\|3`), `spotlight`, `back`, `scroll up\|down\|left\|right [--fingers 1\|2]`, `pinch-in` / `pinch-out`, `rotate`, or `custom <file.json\|json>` (1–5 finger keyframes). |
| `aic touches on\|off\|status` | Toggle on-screen touch visualizer (colored numbered dots + trails above apps & Control Center; off by default, or pass `--show-touches` to any touch/gesture command). |
| `aic type "text"` · `aic key cmd+a backspace` | Keyboard (non-ASCII text is pasted). |
| `aic button home\|lock\|volup\|voldown\|mute` | `home` also wakes the screen. |
| `aic open <bundle id\|url>` | `com.apple.Preferences`, `prefs:root=General`, `sileo://package/<id>`. |
| `aic respring [url]` | Respring without locking, then open `url`. |

## Lessons

- **Look at every screenshot** before the next touch. Wait 1–1.5 s after animations.
- **Testing motion, animations or frame drops**: use `aic record 3 /tmp/clip.mp4 --fps 30` (or `--fps 60`) instead of looping `aic screenshot`. Read the JSON metrics (`effective_fps`, `max_freeze_ms`, `p95_unique_interval_ms`, `stutter_events`) first, then pull `/tmp/clip.mp4` and generate a timestamped filmstrip with `ffmpeg` (`-vf "fps=4,scale=320:-1,tile=4x3"`) to inspect visual continuity.
- **Live view / fast snapshots (`aic stream`)**: binds to `127.0.0.1` only (not exposed on Wi-Fi/LAN). Start with `ssh $H 'aic stream start --port 8765 --fps 20'`, then forward over SSH (`ssh -N -L 8765:127.0.0.1:8765 $H`) and open `http://127.0.0.1:8765/` (or pull single JPEG frames via `curl http://127.0.0.1:8765/frame`). Capture only runs while a client is connected (0% idle CPU); stop with `aic stream stop`.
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
