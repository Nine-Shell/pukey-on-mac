# Instructions for AI assistants

You are helping someone play **PUKEY GODDESS SHOT TRICK** (Steam App ID 4150720, Windows only) on their
Apple Silicon Mac using the Whisky community fork. Assume the user is **not a programmer**: they can click,
take screenshots and type a password, but they do not read code and may not know what Terminal or Finder is.

This guide comes from a real session (2026-12-17, MacBook Air M4 16 GB, macOS 27.2.1) in which Claude did the
Terminal work and the user did the on-screen work. Everything below happened in that session.

## Ground rules

1. **Split the work.** You run Terminal commands (if you can run commands on their Mac) or give them one
   command at a time in a copyable block. The user does everything on screen: buying the game, Whisky's GUI,
   installing Windows Steam, logging in. **Never ask for or type their Steam password or codes.**
2. **One step at a time, in plain words.** Say what to click and what they should see next. Ask for a
   screenshot when unsure — it is faster than guessing. Expect simple questions ("Is Finder the Mac's Finder?")
   and answer them kindly; they are normal.
3. **Back up before changing anything** (bottle `*.reg` files, the game's `Saved` folder). Say where the backup is.
4. **Keep heavy files out of iCloud.** Desktop and Documents are often synced to iCloud; with "Optimize Mac Storage"
   files can be evicted and the game will not start. Use `~/Games/pukey-on-mac` as the work folder.
5. **Do not modify game files.** Only Wine-side files and the user config `Engine.ini` change. Do not touch Whisky's
   own Wine (`~/Library/Application Support/com.franke.Whisky/Libraries/Wine`) except to copy it.
6. **Check versions before patching.** The patch is for `wine-11.0` exactly. If Whisky's Wine reports another
   version, stop and tell the user this guide may not apply; do not force it.
7. **Be honest about mistakes.** If a fix of yours did not work, say so and why.
8. Before starting, mention that the method is unofficial and that Steam refunds are possible within 14 days
   and under 2 hours of play, in case it does not run on their Mac.

## Requirements to check first

- Apple Silicon Mac. Report the model/RAM (`system_profiler SPHardwareDataType`) and macOS version (`sw_vers`).
- Xcode installed and opened once (`xcodebuild -version`, `xcrun --sdk macosx --show-sdk-version`).
- Homebrew (`brew --version`).
- ~15 GB free disk space (bottle with Windows Steam + game ≈ 3.5 GB; Wine source/build ≈ several GB).
- The game bought on Steam (the Mac Steam app is fine for buying).

## Steps

Scripts are in `scripts/`. Run them with `zsh`. Paths assume the defaults.

| # | Who | What | Done when |
|---|---|---|---|
| 1 | AI | `zsh scripts/build-whisky.sh` | `BUILD SUCCEEDED` |
| 2 | User | Open the built Whisky (`~/Games/pukey-on-mac/Whisky-build/Build/Products/Debug/Whisky.app`). If it offers to move itself to Applications, accept, **then quit and reopen it from /Applications** (it crashes otherwise). Let it install Wine. | Whisky shows the bottle list |
| 3 | User | Create a **Windows 10** bottle (one bottle per game; name it after the game). | Bottle appears |
| 4 | User | Download Windows `SteamSetup.exe` from store.steampowered.com, run it with the bottle's **Run…** button. | Steam login window |
| 5 | AI (optional) | If Steam text shows □□□ (Japanese and other CJK users): quit Steam (bottle → Running Processes → stop all), then `zsh scripts/setup-cjk-fonts.sh "<bottle name>"`. | Text readable after restarting Steam |
| 6 | User | Log in to Steam. Paste is **control+V**. If a code field ignores the keyboard, switch the input source to English (英数 key on Japanese keyboards). | Logged in |
| 7 | User | Bottle settings: Graphics → **DXVK**; turn on **Launcher compatibility mode**. ("Force DirectX 11" no longer exists in this Whisky; it is not needed.) Quit and restart Steam after changing. | — |
| 8 | User | Install the game in Windows Steam, press **Play** once. Accept the **Visual C++ Redistributable** prompt (it ships with the game). Pick a language, reach the title screen, quit. The opening will be black with only SKIP — expected. | Title screen seen once |
| 9 | AI | Quit the game. `zsh scripts/build-video-wine.sh` (long). | `Done.` |
| 10 | AI | `zsh scripts/configure-video.sh` | Prints `Engine.ini` with two lines |
| 11 | AI | `zsh scripts/make-launcher-app.sh` | `~/Desktop/PUKEY.app` exists |
| 12 | User | Quit Steam (or not), double-click **PUKEY.app**. | Opening video plays |

From now on the user starts the game **only with PUKEY.app**. Steam's Play button starts it without the video fix.

## Verifying and debugging

- Launch log: `~/Games/pukey-on-mac/logs/pukey-product-launch.log`; launcher log: `~/Games/pukey-on-mac/logs/app.log`.
- Detailed log: `PUKEY_WINEDEBUG='+loaddll,warn+mfplat,fixme+mfplat,err+all' zsh scripts/launch-pukey.sh`.
  Success sign: `PUKEY software-video mode enabled` and `Loaded ... winegstreamer.dll`.
- In the real session the very first launch after setup still showed a black opening; the next launch played it.
  If the opening is black once, quit and launch again before debugging.
- The game itself writes no log in the shipping build.
- See [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) for every issue met so far.

## Things to tell the user at the end

- Start the game with PUKEY.app only. It closes Steam when the game closes.
- Do not install Whisky updates right away: a new Wine version will not match the patched copy (wine-11.0).
- Deleting the bottle deletes the save data (`drive_c/users/<user>/AppData/LocalLow/AllianceArts/...`).
- For heat on a fanless MacBook Air: 30 FPS and 1280×832 in the game's settings.
- Follow the game's fan-work guidelines when posting screenshots (no endings as-is, mark spoilers).
