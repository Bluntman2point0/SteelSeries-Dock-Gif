# SteelSeries Dock Gif

**OLED Studio** is a small Windows app that sends text, still images, animated GIFs and video to the OLED display on the **SteelSeries Arctis Nova Pro base station**.

It is distributed as a **single self-contained executable** — `OLED Studio.exe`. Everything it needs (the display driver, the WebP converter and FFmpeg/FFprobe) is embedded inside that one file. On first run it unpacks its tools into `%TEMP%\OLED Studio`; nothing is installed system-wide and no other downloads are required.

![OLED Studio main window](docs/oled-studio.png)

---

## Requirements

- Windows (64-bit)
- A SteelSeries Arctis Nova Pro base station with its OLED display, connected by USB
- SteelSeries GG / Engine installed so the display is available to other programs
- **No** separate FFmpeg, AutoHotkey, Python or .NET installation is needed — all tools are bundled

---

## Download and run

1. Download `OLED Studio.exe` from the [latest release](../../releases/latest).
   > GitHub replaces spaces with periods in release asset names, so the download may be shown as `OLED.Studio.exe`. It is the same file — rename it to `OLED Studio.exe` if you prefer.
2. Put it anywhere you like (Desktop, Downloads, a USB stick — it does not need a special folder).
3. Double-click it. The first launch unpacks the helper tools (about 200 MB) into `%TEMP%\OLED Studio`, so it may take a few seconds. Later launches are instant.
4. Plug in the base station, then use the window as described in the Help section below.

If Windows SmartScreen warns about an unsigned executable, choose **More info → Run anyway**.

---

## Help — how to use the app

### The window at a glance

| Area | What it does |
| --- | --- |
| **Drop media here** | Drag files here from Explorer, or click **Browse...** to pick them. Up to 20 items can be queued. |
| **Select Gif Folder** | Choose the folder that **Browse...** starts in. This choice is remembered between runs (stored only in your user registry hive). |
| **Save / Load** | Stores the whole Series Playlist (items, order and Each Loop values) plus the FPS and Loops settings to a file, or reads them back from one. The dialogs start in your selected GIF folder. |
| **Clear selection** | Clears the current file selection (does not empty the playlist). |
| **Series Playlist** | The queue of things to display, in order. It is remembered automatically: the playlist (and FPS/Loops) from your last session is restored the next time you open the app. |
| **Remove / Move Up / Move Down / Clear All** | Reorder or empty the playlist. Select an item first. |
| **Text + Add Text** | Type a message and add it to the playlist. |
| **Each Loop** | How long an item is shown; see below. **Set** changes the selected item, **Set All** changes every item. |
| **FPS** | Frame rate used when converting video/GIF to the display format (default 10). |
| **Loops** | How many times the whole playlist repeats. `0` repeats forever. |
| **Play Series** | Starts playing the playlist in a hidden helper process. |
| **Stop Playback / Stop Tray App** | Stops the player / stops the SteelSeries tray application. |
| **Clear / Restore** | Blank the OLED display, or hand it back to SteelSeries. |
| **Help** | Shows these instructions inside the app. |

### Typical workflow

1. **Plug in** the base station and make sure the SteelSeries software is running.
2. **Add media** — drag files onto the window or click **Browse...**. You can add images, GIFs, WebP files and video clips. Each added file becomes one playlist row.
   Your playlist (items, order and Each Loop values) is saved automatically when you close the app and restored on the next launch, so you only set it up once. Use **Save** to keep a named copy and **Load** to bring one back.
3. **Select a GIF folder** (optional) so the file browser opens where your animations live.
4. **Add text** (optional) — type e.g. `HELLO!` and click **Add Text**. A text item is shown for a number of seconds.
5. **Set timing** — select a playlist row, set **Each Loop**, and click **Set**. For a still image or text this is *seconds on screen*; for an animation/GIF/video it is how many times the animation is looped.
6. **Set FPS and Loops** — e.g. FPS `10`, Loops `1`. Use Loops `0` to keep it playing indefinitely.
7. Click **Play Series**. The status line tells you how many items are playing and how many series loops remain.
8. Click **Stop Playback** when done, then **Restore** to give the display back to SteelSeries.

### Supported media

`PNG`, `JPG`, `JPEG`, `BMP`, `ICO`, `TIF`, `TIFF`, `WEBP`, `GIF`, `MP4`, `AVI`, `MOV`, `MKV`, `WEBM`.

Images and WebP files are treated as stills; animated GIFs and videos are converted to a 128×64 GIF and played at the chosen FPS. Everything is scaled to the display resolution automatically.

### Notes and troubleshooting

- **"Select A Gif Folder"** — click **Select Gif Folder** first; this is just the folder used by the file browser.
- **"Display driver unavailable"** — the embedded driver could not be unpacked. Check that `%TEMP%` is writable and restart the app.
- **Nothing appears on the display** — make sure the base station is connected, SteelSeries software is running, and nothing else is currently using the display. Try **Restore** and then **Play Series** again.
- **Slow first launch** — expected: the app is extracting the bundled FFmpeg tools (~200 MB) to `%TEMP%\OLED Studio`.
- **Stopping everything** — **Stop Playback** stops the player; **Stop Tray App** closes the SteelSeries tray helper if it is interfering.
- **Where the remembered playlist lives** — `%APPDATA%\OLED Studio\session.txt`, saved when the window is closed. Delete it to start with an empty playlist. Saved playlists (via **Save**) are plain text files you can put anywhere.

### Command line

- `OLED Studio.exe --selftest` — writes a report of all bundled tools and their paths to `%TEMP%\oled_studio_selftest.txt`, then exits. Useful for verifying a download.
- `OLED Studio.exe --play <playlist.txt> <fps> <loops>` — internal mode used by **Play Series**; not normally needed by hand.

---

## Building from source

The repository contains the AutoHotkey v1.1 source (`OLED Studio.ahk`), the two small helper executables (`ggoled.exe`, `webp2gif.exe`), the icon, and `build.ps1`.

`build.ps1` downloads the official portable AutoHotkey 1.1.37.02 toolchain, obtains FFmpeg/FFprobe if they are not already next to the script, and compiles everything into `dist\OLED Studio.exe`:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

The compiler directives at the top of `OLED Studio.ahk` embed each binary as an RCDATA resource; the script extracts them at runtime. To use your own FFmpeg build, replace `ffmpeg.exe` and `ffprobe.exe` before building.

---

## What is inside the executable

| Component | Purpose | Source / license |
| --- | --- | --- |
| AutoHotkey 1.1.37.02 (Unicode 64-bit) | GUI and orchestration | GPL v2 |
| `ggoled.exe` v0.3.0 | Writes images/GIFs/text to the Arctis Nova Pro OLED over HID | [JerwuQu/ggoled](https://github.com/JerwuQu/ggoled), GPL-3.0 (see `third_party/ggoled/LICENSE`) |
| `webp2gif.exe` | Converts WebP stills to GIF | .NET Framework helper |
| `ffmpeg.exe` / `ffprobe.exe` | Converts images/video to the 128×64 GIF format and counts frames | FFmpeg, LGPL/GPL depending on build |

No personal paths, usernames or machine-specific settings are baked into the executable. The only setting written is the chosen GIF folder under `HKCU\Software\OLED Studio` on the machine running it.

---

## Attribution

The Rust `ggoled.exe` bundled in OLED Studio is an unmodified build of the open-source project **[JerwuQu/ggoled](https://github.com/JerwuQu/ggoled)** at tag **v0.3.0**, built for Windows with the upstream `x86_64-pc-windows-gnu` CI workflow. It is licensed under the **GNU General Public License v3.0**; the full upstream license text is included at `third_party/ggoled/LICENSE`. Credit for that code belongs to its original author, not to this project.

The AutoHotkey script in this repository is original work by this project. `build.ps1` obtains the official AutoHotkey toolchain and FFmpeg at build time from their own sources.

## License / credits

AutoHotkey is licensed under the GNU GPL v2. FFmpeg is licensed under the LGPL/GPL depending on the build used. `ggoled` is GPL-3.0 (see above). Other bundled helper libraries keep their respective licenses. This project itself is provided as-is, without warranty.
