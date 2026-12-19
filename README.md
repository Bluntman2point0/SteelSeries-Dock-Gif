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

---

## Full source (plain text)

The complete source of the app is shown below so you can read exactly what the executable does without downloading it. It is also available as [`OLED Studio.ahk`](OLED%20Studio.ahk) in this repository and can be compiled with `build.ps1`. The bundled `ggoled.exe` is the open-source [JerwuQu/ggoled](https://github.com/JerwuQu/ggoled) project (see `third_party/ggoled/LICENSE`).

```ahk
; <COMPILER: v1.1.37.02>
;@Ahk2Exe-AddResource ggoled.exe, GGOLED_EXE
;@Ahk2Exe-AddResource webp2gif.exe, WEBP2GIF_EXE
;@Ahk2Exe-AddResource ffmpeg.exe, FFMPEG_EXE
;@Ahk2Exe-AddResource ffprobe.exe, FFPROBE_EXE
#NoEnv
#SingleInstance Off
SetWorkingDir %A_ScriptDir%
SetBatchLines -1
AppName := "OLED Studio"
RegRead, GifFolder, HKCU\Software\OLED Studio, GifFolder
SessionDir := A_AppData "\OLED Studio"
SessionFile := SessionDir "\session.txt"
DriverDir := A_Temp "\OLED Studio"
UnpackDriver("GGOLED_EXE", DriverDir "\ggoled.exe")
UnpackDriver("WEBP2GIF_EXE", DriverDir "\webp2gif.exe")
UnpackDriver("FFMPEG_EXE", DriverDir "\ffmpeg.exe")
UnpackDriver("FFPROBE_EXE", DriverDir "\ffprobe.exe")
GG := DriverDir "\ggoled.exe"
WebpHelper := DriverDir "\webp2gif.exe"
FFmpeg := DriverDir "\ffmpeg.exe"
FFprobe := DriverDir "\ffprobe.exe"
FramesDir := A_ScriptDir "\__frames"
SeriesDir := A_ScriptDir "\__series"
LastPID := 0
DropFile := ""
maxch := "format=rgb24,geq=r='max(max(r(X,Y),g(X,Y)),b(X,Y))':g='max(max(r(X,Y),g(X,Y)),b(X,Y))':b='max(max(r(X,Y),g(X,Y)),b(X,Y))'"
filter := "scale=128:64,setsar=1," maxch
PlaylistPath := []
PlaylistEach := []
PlaylistStill := []
If (A_Args[1] = "--play")
{
PlaySeriesLoop(A_Args[2], A_Args[3], A_Args[4])
ExitApp
}
If (A_Args[1] = "--selftest")
{
ggExist := FileExist(GG)
ffExist := FileExist(FFmpeg)
wpExist := FileExist(WebpHelper)
fpExist := FileExist(FFprobe)
FileAppend, GG=[%GG%] exist=%ggExist%`nFFmpeg=[%FFmpeg%] exist=%ffExist%`nFFprobe=[%FFprobe%] exist=%fpExist%`nWebp2Gif=[%WebpHelper%] exist=%wpExist%`n, %A_Temp%\oled_studio_selftest.txt
ExitApp
}
If WinExist("OLED Studio ahk_class AutoHotkeyGUI")
{
WinActivate
ExitApp
}
FileRemoveDir, %FramesDir%, 1
FileRemoveDir, %SeriesDir%, 1
OnMessage(0x233, "WM_DROPFILES")
BgRGB := "2E1156", PanelRGB := "4A1F80", EditRGB := "F0E6FF"
TextRGB := "FFFFFF", MutedRGB := "E0B8FF", CyanRGB := "00FFF0", MagentaRGB := "FF2FB3", LimeRGB := "C8FF00"
BgRef := RGBtoRef(BgRGB), PanelRef := RGBtoRef(PanelRGB), EditRef := RGBtoRef(EditRGB)
TextRef := RGBtoRef(TextRGB), MutedRef := RGBtoRef(MutedRGB), CyanRef := RGBtoRef(CyanRGB)
EditTextRef := RGBtoRef("2A0A4A")
MagentaRef := RGBtoRef(MagentaRGB), LimeRef := RGBtoRef(LimeRGB)
BgBrush := DllCall("gdi32\CreateSolidBrush", "UInt", BgRef, "Ptr")
PanelBrush := DllCall("gdi32\CreateSolidBrush", "UInt", PanelRef, "Ptr")
EditBrush := DllCall("gdi32\CreateSolidBrush", "UInt", EditRef, "Ptr")
OnMessage(0x0133, "WM_CTLCOLOREDIT")
OnMessage(0x0134, "WM_CTLCOLORBTN")
OnMessage(0x0138, "WM_CTLCOLORSTATIC")
Rainbow := []
Loop, 60
{
hex := HSVtoRGB((A_Index - 1) * 6, 1.0, 1.0)
Rainbow.Push({rgb: hex, brush: 0})
}
HueOffset := 0
Gui, Color, %BgRGB%
Gui, Font, s16 Bold, Segoe UI
Gui, Add, Text, x24 y10 w600 +BackgroundTrans vMainTitle, OLED Studio
Gui, Font, s9, Segoe UI
Gui, Add, Text, x24 y50 w600 h22 +BackgroundTrans vSubTitle, NEON build 2 - Send text, images, GIFs or video to the Arctis Nova Pro base station display.
Gui, Font, s10, Segoe UI
Loop, 33
{
x := 24 + (A_Index - 1) * 19
Gui, Add, Progress, x%x% y74 w17 h8 vStripT%A_Index% Background%PanelRGB% -Smooth, 100
x := 24 + (A_Index - 1) * 19
Gui, Add, Progress, x%x% y638 w17 h8 vStripB%A_Index% Background%PanelRGB% -Smooth, 100
}
Gui, Add, GroupBox, x24 y84 w620 h96 vG1,
Gui, Font, s11 Bold, Comic Sans MS
Gui, Add, Text, x34 y86 w420 h18 +BackgroundTrans, File (drag & drop or browse)
Gui, Font, s10, Segoe UI
Gui, Add, Text, x40 y110 w588 h30 +Border Center vDropZone, Drop media here (up to 20 in the playlist)
Gui, Add, Button, x40 y142 w110 h26 gBrowse, Browse...
Gui, Add, Button, x155 y142 w100 h26 gClearDrop, Clear selection
Gui, Add, Button, x260 y142 w140 h26 gSelectGifFolder, Select Gif Folder
Gui, Add, Text, x405 y147 w225 h20 +BackgroundTrans vFolderLabel, %GifFolder%
Gui, Add, GroupBox, x24 y192 w620 h270 vG2,
Gui, Font, s11 Bold, Comic Sans MS
Gui, Add, Text, x34 y194 w420 h18 +BackgroundTrans, Series Playlist (up to 20) - plays in order
Gui, Font, s10, Segoe UI
Gui, Add, ListView, x40 y218 w400 h150 vPlaylistList -Multi, Item
Gui, Add, Button, x450 y218 w120 h26 gPlaylistRemove, Remove
Gui, Add, Button, x450 y252 w120 h26 gPlaylistUp, Move Up
Gui, Add, Button, x450 y286 w120 h26 gPlaylistDown, Move Down
Gui, Add, Button, x450 y320 w120 h26 gPlaylistClear, Clear All
Gui, Add, Edit, x40 y376 w300 h24 vTextValue, HELLO!
Gui, Add, Button, x350 y373 w100 h28 gAddText, Add Text
Gui, Add, Text, x40 y410 w70 h20 +BackgroundTrans, Each Loop:
Gui, Add, Edit, x115 y406 w60 h22 vEachLoop, 1
Gui, Add, Button, x185 y403 w60 h26 gEachSet, Set
Gui, Add, Button, x250 y403 w70 h26 gEachSetAll, Set All
Gui, Add, Button, x450 y403 w120 h28 gPlaySeries, Play Series
Gui, Add, Button, x40 y432 w80 h26 gSavePlaylist, Save
Gui, Add, Button, x125 y432 w80 h26 gLoadPlaylist, Load
Gui, Add, GroupBox, x24 y476 w620 h72 vG3,
Gui, Font, s11 Bold, Comic Sans MS
Gui, Add, Text, x34 y478 w200 h18 +BackgroundTrans, Playback
Gui, Font, s10, Segoe UI
Gui, Add, Text, x40 y502 w80 h20 +BackgroundTrans, FPS:
Gui, Add, Edit, x120 y498 w70 h22 vFPSValue, 10
Gui, Add, Text, x210 y502 w80 h20 +BackgroundTrans, Loops:
Gui, Add, Edit, x290 y498 w70 h22 vLoopsValue, 1
Gui, Add, Button, x24 y564 w120 h34 gStopAllPlayback, Stop Playback
Gui, Add, Button, x154 y564 w110 h34 gStopTray, Stop Tray App
Gui, Add, Button, x274 y564 w90 h34 gClearDisplay, Clear
Gui, Add, Button, x374 y564 w110 h34 gRestoreDisplay, Restore
Gui, Add, Button, x484 y564 w110 h34 gShowHelp, Help
Gui, Add, Text, x24 y614 w620 h22 +BackgroundTrans vStatus, Ready.
Gui, +E0x10
GuiControlGet, TitleHwnd, Hwnd, MainTitle
GuiControlGet, SubHwnd, Hwnd, SubTitle
GuiControlGet, StatusHwnd, Hwnd, Status
GuiControlGet, GB1Hwnd, Hwnd, G1
GuiControlGet, GB2Hwnd, Hwnd, G2
GuiControlGet, GB3Hwnd, Hwnd, G3
SetTimer, FlowStrip, 120
If FileExist(SessionFile)
LoadPlaylistFrom(SessionFile, false)
Gui, Show, w668 h650, %AppName%
WinGet, GuiHwnd, ID, %AppName%
GuiControlGet, hLV, Hwnd, PlaylistList
SendMessage, 0x1001, 0, %EditRef%, , ahk_id %hLV%
SendMessage, 0x1024, 0, %EditTextRef%, , ahk_id %hLV%
SendMessage, 0x1026, 0, %EditRef%, , ahk_id %hLV%
hIconBig := 0, hIconSmall := 0
DllCall("shell32\ExtractIconExW", "Str", A_ScriptFullPath, "Int", 0, "Ptr*", hIconBig, "Ptr*", hIconSmall, "UInt", 1)
hIconBig := hIconBig & 0xFFFFFFFF, hIconSmall := hIconSmall & 0xFFFFFFFF
If (hIconBig)
DllCall("SendMessageW", "Ptr", GuiHwnd, "UInt", 0x80, "Ptr", 1, "Ptr", hIconBig)
If (hIconSmall)
DllCall("SendMessageW", "Ptr", GuiHwnd, "UInt", 0x80, "Ptr", 0, "Ptr", hIconSmall)
return
FlowStrip:
HueOffset := Mod(HueOffset + 2, 60)
Loop, 33
{
idx := Mod(A_Index + HueOffset - 1, 60) + 1
col := Rainbow[idx].rgb
GuiControl, +c%col%, StripT%A_Index%
GuiControl, +c%col%, StripB%A_Index%
}
return
GuiClose:
Gosub, StopAllPlayback
FileRemoveDir, %FramesDir%, 1
FileRemoveDir, %SeriesDir%, 1
FileCreateDir, %SessionDir%
SavePlaylistTo(SessionFile)
ExitApp
WM_DROPFILES(wParam, lParam)
{
global DropFile
cnt := DllCall("shell32\DragQueryFileW", "Ptr", wParam, "UInt", 0xFFFFFFFF, "Ptr", 0, "UInt", 0)
If (cnt < 1)
return 0
Loop, %cnt%
{
VarSetCapacity(buf, 8192, 0)
DllCall("shell32\DragQueryFileW", "Ptr", wParam, "UInt", A_Index - 1, "Ptr", &buf, "UInt", 2047)
p := StrGet(&buf)
If (InStr(FileExist(p), "D"))
continue
If (A_Index = 1 || DropFile = "")
DropFile := p
AddPlaylistFile(p)
}
DllCall("shell32\DragFinish", "Ptr", wParam)
GuiControl,, Status, Dropped %cnt% file(s).
return 0
}
AddPlaylistFile(path)
{
global PlaylistPath, PlaylistEach, PlaylistStill
If (PlaylistPath.MaxIndex() >= 20)
{
GuiControl,, Status, Playlist is full (20 items).
return false
}
PlaylistPath.Push(path)
PlaylistEach.Push(1)
PlaylistStill.Push(IsStillFile(path))
RefreshPlaylist()
return true
}
ProbeFrames(media)
{
global FFprobe
frames := 0
If (!FileExist(FFprobe))
return frames
probeOut := A_Temp "\oled_probe_" A_TickCount ".txt"
FileDelete, %probeOut%
pcmd := Chr(34) A_ComSpec Chr(34) " /c " Chr(34) Chr(34) FFprobe Chr(34) " -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of default=noprint_wrappers=1:nokey=1 " Chr(34) media Chr(34) " > " Chr(34) probeOut Chr(34) Chr(34)
RunWait, %pcmd%,, Hide
If FileExist(probeOut)
{
FileRead, ptxt, %probeOut%
ptxt := Trim(ptxt, " `t`r`n")
If ptxt is integer
frames := ptxt + 0
}
FileDelete, %probeOut%
return frames
}
IsStillFile(path)
{
global WebpHelper
SplitPath, path,,, ext
StringLower, ext, ext
If (ext = "webp")
{
If (!FileExist(WebpHelper))
return false
tmp := A_Temp "\oled_still_" A_TickCount ".gif"
FileDelete, %tmp%
RunWait, % Chr(34) WebpHelper Chr(34) " " Chr(34) path Chr(34) " " Chr(34) tmp Chr(34) " 128 64",, Hide
frames := ProbeFrames(tmp)
FileDelete, %tmp%
return (frames > 0) ? (frames = 1) : false
}
If (InStr("|png|jpg|jpeg|bmp|ico|tif|tiff|gif|", "|" ext "|"))
{
frames := ProbeFrames(path)
If (frames > 0)
return (frames = 1)
return InStr("|png|jpg|jpeg|bmp|ico|tif|tiff|", "|" ext "|") ? true : false
}
return false
}
SavePlaylistTo(file)
{
global PlaylistPath, PlaylistEach, PlaylistStill
GuiControlGet, fps, , FPSValue
GuiControlGet, loops, , LoopsValue
content := "#OLED Studio playlist v2`n#fps`t" fps "`n#loops`t" loops "`n"
For i, p in PlaylistPath
content .= PlaylistEach[i] "`t" (PlaylistStill[i] ? 1 : 0) "`t" p "`n"
tmp := file ".tmp"
FileDelete, %tmp%
FileAppend, %content%, %tmp%
If (!FileExist(tmp))
return false
FileMove, %tmp%, %file%, 1
return (ErrorLevel = 0)
}
LoadPlaylistFrom(file, showStatus := true)
{
global PlaylistPath, PlaylistEach, PlaylistStill
PlaylistPath := [], PlaylistEach := [], PlaylistStill := []
Loop, Read, %file%
{
line := A_LoopReadLine
If (line = "")
continue
If (SubStr(line, 1, 1) = "#")
{
tab := InStr(line, A_Tab)
If (tab)
{
key := SubStr(line, 2, tab - 2)
val := SubStr(line, tab + 1)
If (key = "fps")
GuiControl,, FPSValue, %val%
Else If (key = "loops")
GuiControl,, LoopsValue, %val%
}
continue
}
tab := InStr(line, A_Tab)
If (!tab)
continue
each := SubStr(line, 1, tab - 1) + 0
rest := SubStr(line, tab + 1)
tab2 := InStr(rest, A_Tab)
If (tab2)
{
still := SubStr(rest, 1, tab2 - 1) = "1"
path := SubStr(rest, tab2 + 1)
}
Else
{
path := rest
still := (SubStr(path, 1, 5) = "TEXT|") ? true : IsStillFile(path)
}
If (PlaylistPath.MaxIndex() >= 20)
break
PlaylistPath.Push(path)
PlaylistEach.Push(each)
PlaylistStill.Push(still)
}
RefreshPlaylist()
If (showStatus)
{
cnt := PlaylistPath.MaxIndex()
GuiControl,, Status, Loaded %cnt% playlist item(s) from %file%.
}
}
RefreshPlaylist()
{
global PlaylistPath, PlaylistEach
Gui, 1:ListView, PlaylistList
sel := LV_GetNext(0)
LV_Delete()
For i, p in PlaylistPath
{
If (SubStr(p, 1, 5) = "TEXT|")
LV_Add("", i ". TEXT: " SubStr(p, 6) "   [" PlaylistEach[i] "s]")
Else If (PlaylistStill[i])
LV_Add("", i ". " p "   [" PlaylistEach[i] "s]")
Else
LV_Add("", i ". " p "   [each x" PlaylistEach[i] "]")
}
If (sel)
LV_Modify(sel, "+Select")
LV_ModifyCol(1, "AutoHdr")
}
SelectedRow()
{
Gui, 1:ListView, PlaylistList
return LV_GetNext(0)
}
SwapPlaylist(a, b)
{
global PlaylistPath, PlaylistEach, PlaylistStill
t := PlaylistPath[a], PlaylistPath[a] := PlaylistPath[b], PlaylistPath[b] := t
t := PlaylistEach[a], PlaylistEach[a] := PlaylistEach[b], PlaylistEach[b] := t
t := PlaylistStill[a], PlaylistStill[a] := PlaylistStill[b], PlaylistStill[b] := t
}
PlaylistRemove:
row := SelectedRow()
If (!row)
{
GuiControl,, Status, Select a playlist item first.
return
}
Gui, 1:ListView, PlaylistList
LV_Delete(row)
PlaylistPath.RemoveAt(row)
PlaylistEach.RemoveAt(row)
PlaylistStill.RemoveAt(row)
RefreshPlaylist()
return
PlaylistUp:
row := SelectedRow()
If (row <= 1)
return
SwapPlaylist(row, row - 1)
RefreshPlaylist()
Gui, 1:ListView, PlaylistList
LV_Modify(0, "-Select")
LV_Modify(row - 1, "+Select")
return
PlaylistDown:
row := SelectedRow()
If (!row || row >= PlaylistPath.MaxIndex())
return
SwapPlaylist(row, row + 1)
RefreshPlaylist()
Gui, 1:ListView, PlaylistList
LV_Modify(0, "-Select")
LV_Modify(row + 1, "+Select")
return
PlaylistClear:
PlaylistPath := []
PlaylistEach := []
PlaylistStill := []
RefreshPlaylist()
GuiControl,, Status, Playlist cleared.
return
SavePlaylist:
If (PlaylistPath.MaxIndex() < 1)
{
GuiControl,, Status, Playlist is empty, nothing to save.
return
}
startDir := (GifFolder = "") ? SessionDir : GifFolder
FileCreateDir, %startDir%
FileSelectFile, f, S16, %startDir%\playlist.txt, Save playlist, Playlist files (*.txt)
If (f = "")
return
SplitPath, f,,, fExt
If (fExt = "")
f .= ".txt"
If (SavePlaylistTo(f))
GuiControl,, Status, Playlist saved: %f%
Else
GuiControl,, Status, Could not save playlist.
return
LoadPlaylist:
startDir := (GifFolder = "") ? SessionDir : GifFolder
FileSelectFile, f, 3, %startDir%, Load playlist, Playlist files (*.txt)
If (f = "")
return
If (!FileExist(f))
{
GuiControl,, Status, File not found.
return
}
Gosub, StopAllPlayback
LoadPlaylistFrom(f, true)
return
EachSet:
Gui, 1:Submit, NoHide
row := SelectedRow()
If (!row)
{
GuiControl,, Status, Select a playlist item first.
return
}
If EachLoop is not number
{
GuiControl,, Status, Each Loop must be a number.
return
}
PlaylistEach[row] := EachLoop
RefreshPlaylist()
GuiControl,, Status, Each Loop for item %row% set to %EachLoop%.
return
EachSetAll:
Gui, 1:Submit, NoHide
If EachLoop is not number
{
GuiControl,, Status, Each Loop must be a number.
return
}
If (PlaylistPath.MaxIndex() < 1)
{
GuiControl,, Status, Add GIFs to the playlist first.
return
}
Loop, % PlaylistPath.MaxIndex()
PlaylistEach[A_Index] := EachLoop
RefreshPlaylist()
GuiControl,, Status, Each Loop for all items set to %EachLoop%.
return
Browse:
FileSelectFile, f, M1, %GifFolder%, Select media, Media (*.png;*.jpg;*.jpeg;*.bmp;*.gif;*.webp;*.ico;*.mp4;*.avi;*.mov;*.mkv;*.webm)|All files (*.*)
If (f = "")
return
dir := ""
first := true
Loop, Parse, f, `n
{
line := A_LoopField
If (line = "")
continue
If (InStr(FileExist(line), "D"))
{
dir := line
continue
}
If (!InStr(line, ":\") && (dir != ""))
line := dir "\" line
If (first)
{
DropFile := line
first := false
}
AddPlaylistFile(line)
}
GuiControl,, Status, Added to playlist.
return
ClearDrop:
DropFile := ""
GuiControl,, Status, Selection cleared.
return
CheckGG()
{
global GifFolder
If (GifFolder = "")
{
GuiControl,, Status, Select A Gif Folder
return false
}
return true
}
CheckDriver()
{
global GG
If (!FileExist(GG))
{
GuiControl,, Status, Display driver unavailable.
return false
}
return true
}
UnpackDriver(resName, outPath)
{
FileCreateDir, %A_Temp%\OLED Studio
hMod := DllCall("GetModuleHandleW", "Ptr", 0, "Ptr")
hRes := DllCall("FindResourceW", "Ptr", hMod, "Str", resName, "Ptr", 10, "Ptr")
If (!hRes)
return false
resSize := DllCall("SizeofResource", "Ptr", hMod, "Ptr", hRes, "UInt")
curSize := 0
If FileExist(outPath)
FileGetSize, curSize, %outPath%
If (curSize = resSize)
return true
hMem := DllCall("LoadResource", "Ptr", hMod, "Ptr", hRes, "Ptr")
ptr := DllCall("LockResource", "Ptr", hMem, "Ptr")
If (!ptr)
return false
VarSetCapacity(buf, resSize, 0)
DllCall("RtlMoveMemory", "Ptr", &buf, "Ptr", ptr, "UPtr", resSize)
Try
{
f := FileOpen(outPath, "w")
f.RawWrite(buf, resSize)
f.Close()
}
return true
}
SelectGifFolder:
FileSelectFolder, selFolder, %GifFolder%, 3, Select a folder for your GIFs
If (selFolder = "")
return
SetGifFolder(selFolder)
GuiControl,, Status, GIF folder: %selFolder%
return
SetGifFolder(dir)
{
global GifFolder
GifFolder := dir
RegWrite, REG_SZ, HKCU\Software\OLED Studio, GifFolder, %dir%
GuiControl,, FolderLabel, %dir%
}
AddText:
Gui, 1:Submit, NoHide
If (PlaylistPath.MaxIndex() >= 20)
{
GuiControl,, Status, Playlist is full (20 items).
return
}
If (Trim(TextValue) = "")
{
GuiControl,, Status, Type some text first.
return
}
PlaylistPath.Push("TEXT|" StrReplace(TextValue, A_Tab, " "))
PlaylistEach.Push(2)
PlaylistStill.Push(true)
RefreshPlaylist()
GuiControl,, Status, Text added to playlist (Each Loop = seconds shown).
return
PlaySeries:
If (PlaylistPath.MaxIndex() < 1)
{
GuiControl,, Status, Add GIFs to the playlist first.
return
}
If (!CheckGG())
return
Gui, 1:Submit, NoHide
fps := (FPSValue = "") ? 10 : FPSValue
series := (LoopsValue = "") ? 1 : LoopsValue
row := SelectedRow()
If (row)
{
If EachLoop is number
{
PlaylistEach[row] := EachLoop
RefreshPlaylist()
}
}
Gosub, StopAllPlayback
RunWait, taskkill /IM ggoled_app.exe /F,, Hide
FileRemoveDir, %SeriesDir%, 1
FileCreateDir, %SeriesDir%
plFile := SeriesDir "\playlist.txt"
content := ""
For i, p in PlaylistPath
content .= PlaylistEach[i] "`t" p "`n"
FileAppend, %content%, %plFile%
Cmd := Chr(34) A_ScriptFullPath Chr(34) " --play " Chr(34) plFile Chr(34) " " fps " " series
Run, %Cmd%,, Hide, LastPID
cnt := PlaylistPath.MaxIndex()
GuiControl,, Status, Series started: %cnt% items, series loops: %series%.
return
PlaySeriesLoop(file, fps, series)
{
global GG, WebpHelper, FFmpeg, SeriesDir, filter
If (fps = "")
fps := 10
If (series = "")
series := 1
ItemDir := SeriesDir "\items"
FileRemoveDir, %ItemDir%, 1
FileCreateDir, %ItemDir%
outGif := ItemDir "\item.gif"
Loop
{
Loop, Read, %file%
{
line := A_LoopReadLine
If (line = "")
continue
tab := InStr(line, A_Tab)
If (!tab)
continue
each := SubStr(line, 1, tab - 1) + 0
path := SubStr(line, tab + 1)
If (SubStr(path, 1, 5) = "TEXT|")
{
txt := StrReplace(SubStr(path, 6), Chr(34), "'")
RunWait, % Chr(34) GG Chr(34) " text " Chr(34) txt Chr(34),, Hide
If (each < 1)
each := 1
Sleep, % each * 1000
continue
}
If (!FileExist(path))
continue
SplitPath, path,,, ext
StringLower, ext, ext
isStatic := InStr("|png|jpg|jpeg|bmp|ico|tif|tiff|", "|" ext "|") ? true : false
outMedia := isStatic ? ItemDir "\item.png" : outGif
FileDelete, %outGif%
FileDelete, %ItemDir%\item.png
ok := 0
If ((ext = "webp") && FileExist(WebpHelper))
{
RunWait, % Chr(34) WebpHelper Chr(34) " " Chr(34) path Chr(34) " " Chr(34) outGif Chr(34) " 128 64",, Hide
ok := (ErrorLevel = 0 && FileExist(outGif))
}
Else If (FileExist(FFmpeg))
{
fc := Chr(34) FFmpeg Chr(34) " -y -i " Chr(34) path Chr(34)
If (ext = "mp4" || ext = "avi" || ext = "mov" || ext = "mkv" || ext = "webm")
fc .= " -r " fps
fc .= " -vf " Chr(34) filter Chr(34)
If (isStatic)
fc .= " -frames:v 1"
Else If (ext != "gif")
fc .= " -loop 0"
fc .= " " Chr(34) outMedia Chr(34)
RunWait, %fc%,, Hide
ok := (ErrorLevel = 0 && FileExist(outMedia))
}
If (!ok)
continue
frames := ProbeFrames(outMedia)
If (isStatic || frames = 1)
{
RunWait, % Chr(34) GG Chr(34) " img " Chr(34) outMedia Chr(34),, Hide
If (each < 1)
each := 1
Sleep, % each * 1000
continue
}
RunWait, % Chr(34) GG Chr(34) " anim -r " fps " -l " each " " Chr(34) outGif Chr(34),, Hide
}
If (series != 0 && A_Index >= series)
break
}
FileRemoveDir, %ItemDir%, 1
}
StopPlayback:
If (LastPID)
Process, Close, %LastPID%
LastPID := 0
GuiControl,, Status, Playback stopped.
return
StopAllPlayback:
Gosub, StopPlayback
RunWait, taskkill /IM ggoled.exe /F,, Hide
return
StopTray:
RunWait, taskkill /IM ggoled_app.exe /F,, Hide
GuiControl,, Status, Tray app stopped.
return
ClearDisplay:
Gosub, StopAllPlayback
If (!CheckDriver())
return
Cmd := Chr(34) GG Chr(34) " clear"
Run, %Cmd%,, Hide
GuiControl,, Status, Display cleared.
return
RestoreDisplay:
Gosub, StopAllPlayback
If (!CheckDriver())
return
Cmd := Chr(34) GG Chr(34) " return"
Run, %Cmd%,, Hide
GuiControl,, Status, Normal SteelSeries display restored.
return
ShowHelp:
helpMsg := "OLED Studio sends text, images, GIFs and video to the OLED display on the SteelSeries Arctis Nova Pro base station.`n`n1. Plug in the base station and make sure SteelSeries GG / Engine is installed.`n2. Add media: drag files onto the window or click Browse... (up to 20 items).`n3. Click Select Gif Folder to choose a folder for your GIFs (saved for next time).`n4. Arrange the playlist with Remove / Move Up / Move Down.`n5. Save / Load store the playlist (with FPS and Loops) to a file and read it back.`n6. The playlist, FPS and Loops are remembered automatically and restored the next time the app starts.`n7. Type text and click Add Text to show a message (Each Loop = seconds).`n8. Set FPS and Loops, then click Play Series. Loops = 0 repeats forever.`n9. Stop Playback ends playback; Clear / Restore reset the display.`n`nSupported: PNG, JPG, JPEG, BMP, ICO, TIFF, WebP, GIF, MP4, AVI, MOV, MKV, WEBM.`nAll required tools are bundled inside this single EXE - nothing else to install."
MsgBox, 64, OLED Studio - Help, %helpMsg%
return

WM_CTLCOLORSTATIC(wParam, lParam, msg, hwnd)
{
global BgRef, BgBrush, TextRef, MutedRef, CyanRef, MagentaRef, LimeRef
global GB1Hwnd, GB2Hwnd, GB3Hwnd
col := CyanRef
if (hwnd = TitleHwnd)
col := CyanRef
else if (hwnd = SubHwnd)
col := MutedRef
else if (hwnd = StatusHwnd)
col := LimeRef
else if (hwnd = GB1Hwnd || hwnd = GB2Hwnd || hwnd = GB3Hwnd)
col := MagentaRef
DllCall("gdi32\SetTextColor", "Ptr", wParam, "UInt", col)
DllCall("gdi32\SetBkColor", "Ptr", wParam, "UInt", BgRef)
DllCall("gdi32\SetBkMode", "Ptr", wParam, "Int", 1)
return BgBrush
}
WM_CTLCOLOREDIT(wParam, lParam, msg, hwnd)
{
global EditRef, EditBrush, CyanRef, EditTextRef
DllCall("gdi32\SetTextColor", "Ptr", wParam, "UInt", EditTextRef)
DllCall("gdi32\SetBkColor", "Ptr", wParam, "UInt", EditRef)
return EditBrush
}
WM_CTLCOLORBTN(wParam, lParam, msg, hwnd)
{
global PanelRef, PanelBrush, CyanRef
DllCall("gdi32\SetTextColor", "Ptr", wParam, "UInt", CyanRef)
DllCall("gdi32\SetBkColor", "Ptr", wParam, "UInt", PanelRef)
return PanelBrush
}
RGBtoRef(rgb)
{
rgb := "0x" . rgb
r := (rgb >> 16) & 0xFF, g := (rgb >> 8) & 0xFF, b := rgb & 0xFF
return (b << 16) | (g << 8) | r
}
HSVtoRGB(h, s, v)
{
c := v * s
x := c * (1 - Abs(Mod(h / 60, 2) - 1))
m := v - c
if (h < 60)
r := c, g := x, b := 0
else if (h < 120)
r := x, g := c, b := 0
else if (h < 180)
r := 0, g := c, b := x
else if (h < 240)
r := 0, g := x, b := c
else if (h < 300)
r := x, g := 0, b := c
else
r := c, g := 0, b := x
return Hex2(Round((r + m) * 255)) Hex2(Round((g + m) * 255)) Hex2(Round((b + m) * 255))
}
Hex2(n)
{
chars := "0123456789ABCDEF"
return SubStr(chars, (n >> 4) + 1, 1) SubStr(chars, (n & 15) + 1, 1)
}
```
