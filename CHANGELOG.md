# Changelog

All notable changes to GenerousMonitor are documented here.
Format loosely follows [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

### Added
- **Pin a window (keep it Activated for good)** — a per-row **Pin** switch. Unlike
  the once-at-launch restore below, a pinned window is kept Activated
  *continuously*: GenerousMonitor re-Activates it the moment a matching window
  reappears — when a closed pinned app is **reopened mid-session**, or when it
  wasn't running at launch — and a pin is **never auto-dropped**. A live pin is
  tracked by **window handle**, so pinning one window never affects sibling windows
  of the same app and a retitle or minimize won't drop it; re-finding a pin after
  its window has **closed** is best effort, by process + title (saved to
  `config.json`, so pins survive restarts). Pinning a not-yet-Activated window also
  Activates it; turning a window's capture switch off clears its pin.
- **Remember selections across restarts** — the Activated windows and the
  taskbar-hidden windows are saved to `config.json` by **(process, title)** and
  re-applied to matching windows on the next launch. Best effort by design, since
  Windows HWNDs aren't stable across restarts: a window that isn't open or whose
  title changed is skipped, and windows sharing a process+title are all restored.
  (This re-adds cross-restart persistence that 1.0 dropped, but keyed per-window
  and applied only once at startup — so it does not reintroduce the old
  per-process re-assert behavior that pulled in sibling windows.)
- **Hide from the taskbar** — a per-window **Taskbar** switch on each row removes
  that window's taskbar button while the window stays fully visible and usable on
  the desktop, via the shell's `ITaskbarList::DeleteTab` / `AddTab` (cross-process,
  no injection, driven through raw `ctypes` COM vtable calls — still no
  third-party packages). It is **independent of capture exclusion**, so either can
  be used without the other. A background check (its own ~2s timer, so it also
  works while running in the background) re-applies the hiding if a window re-adds
  its own taskbar button or the boss key restores it. Quitting restores every
  taskbar button it hid, so none are left missing.

## [1.0.0] - 2026-07-06

Initial release.

### Added
- **Capture exclusion** — hide chosen windows from screen shares, recordings, and
  screenshots via `SetWindowDisplayAffinity(WDA_EXCLUDEFROMCAPTURE)`. On Windows
  builds older than 10 2004 it falls back to `WDA_MONITOR` (window shows black).
- **Cross-process injection** — sets capture exclusion on windows owned by other
  processes by running a shellcode stub via `VirtualAllocEx` +
  `WriteProcessMemory` + `CreateRemoteThread` (the API only succeeds from the
  window's owning process). Both **64-bit (x64 stub)** and **32-bit / WOW64 (x86
  stub**, with the export resolved from `SysWOW64\user32.dll`) targets are
  supported.
- **Hide from view (boss key)** — fully hide all activated apps from the desktop
  and taskbar with `ShowWindow(SW_HIDE)` and restore them on the next press;
  hidden apps keep running in the background.
- **Live window list** — each app's icon, a toggle switch, the window title, and
  the process name. Updates automatically (~2s) without flicker, losing scroll
  position, or losing the selection. Includes a search filter.
- **Per-window activation** — Activating a window affects only that window, never
  other windows of the same process; a background check re-applies exclusion (on
  its own timer, so it works even while running in the background) if a window
  loses it.
- **App-icon extraction** — icons pulled with `SHGetFileInfoW` and encoded to PNG
  in pure Python (no Pillow), composited with the toggle in one column.
- **Theming** — System / Light / Dark selector (System follows the Windows app
  theme), including a themed title bar. The choice is remembered.
- **Global hotkeys**:
  - `Ctrl+Alt+H` — toggle capture on the selected window
  - `Ctrl+Alt+A` — toggle capture on GenerousMonitor's own window
  - `Ctrl+Alt+L` — toggle capture on all activated apps
  - `Ctrl+Alt+G` — hide all activated apps from view / restore (boss key)
  - `Right Ctrl + Right Alt + Left Shift + X` — show / hide the GenerousMonitor
    window itself (side-specific chord via a low-level keyboard hook)
- **Background operation** — runs as a tool window with **no taskbar button, no
  alt-tab entry, and no tray icon**; hotkeys stay active while hidden. A second
  launch reopens the running instance (single instance) without a new UAC prompt.
- **Self-elevation** — relaunches through UAC to obtain the admin rights needed
  for injection; the frozen exe carries a `requireAdministrator` manifest.
- **Standalone build** — one-file `dist/GenerousMonitor.exe` via PyInstaller
  (`GenerousMonitor.spec`), no Python required to run.

### Safety
- Quitting normally restores any windows hidden from view, so none are stranded.
- Hotkey conflicts are reported per-key in the status bar instead of failing
  silently.
