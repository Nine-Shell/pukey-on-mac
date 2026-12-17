# Troubleshooting

Every problem below actually happened during the author's setup (2026-12-17).

| Symptom | Cause | Fix |
|---|---|---|
| Whisky crashes when opening the bottle settings, right after first launch | Whisky was moved to /Applications while running and lost its bundled resources | Quit it, reopen it from /Applications |
| Windows Steam installer progress bar stops | It stalled when Whisky crashed | Bottle → Running Processes → stop all, then run `C:\Program Files (x86)\Steam\Steam.exe` with **Run…** |
| Not sure how to stop processes in a bottle | — | Bottle → **Running Processes** → the stop button at the top right |
| Two Steam icons in the bottle | `Steam.exe` and `steam.exe` are the same file (macOS is case-insensitive) | Unpin either one |
| Steam shows □□□ instead of Japanese | No CJK font in the bottle; Steam's UI uses DirectWrite, which looks for "Noto Sans CJK JP" | `scripts/setup-cjk-fonts.sh` (GDI-only font settings are not enough). Write `REG_MULTI_SZ` values with `wine reg add`, not with a REGEDIT4 .reg file |
| Cannot paste the password | Windows apps paste with Ctrl | **control+V** |
| Keyboard does nothing in the Steam Guard code field | Japanese input mode is on | Switch to English input (英数 key) |
| "Force DirectX 11" is missing | Removed in this Whisky fork | Not needed; the launcher passes `-d3d11` |
| "Microsoft Visual C++ 2015-2022 Redistributable (x64) is required" | Normal first-run prerequisite | Click **Yes**; it installs silently |
| Language screen has a glitch at the edge | Rendering hiccup on first run | Ignore |
| Black screen with only SKIP at the opening | Videos need the fix | Steps 9–11 of AGENTS.md; launch via PUKEY.app |
| Opening still black on the first launch after the fix | Unknown (first launch) | Quit and launch again |
| Short freeze after choosing the first drink | Known issue on some setups | Was under 1 second here; just wait |
| MacBook Air gets hot | 2560×1664 at 60 FPS | 30 FPS, 1280×832 in game settings |
| Launcher app did nothing | The app exited and macOS stopped its background helper | Fixed: the generated app runs in the foreground (LSUIElement) |
| Script Editor opens by itself | `display notification` from a script launches Script Editor | Fixed: the launcher uses dialogs only |
| Steam stays open after quitting the game | — | Fixed: the launcher runs `steam.exe -shutdown` for that bottle only |
