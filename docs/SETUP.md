# Setup guide (for humans)

If you use an AI assistant, let it follow [AGENTS.md](../AGENTS.md) — it does the Terminal parts.
This page is the same procedure written for doing it yourself.

**Before you start:** this is unofficial. Steam refunds are possible within 14 days and under 2 hours of play,
so try early. You need an Apple Silicon Mac, Xcode (opened once), Homebrew, about 15 GB free, and the game on Steam.

## 1. Build Whisky
```
zsh scripts/build-whisky.sh
```
Open `~/Games/pukey-on-mac/Whisky-build/Build/Products/Debug/Whisky.app`. If it offers to move itself to
Applications, accept, then **quit and reopen it from Applications**. Let it install Wine.

## 2. Windows Steam in a bottle
1. Create a **Windows 10** bottle named after the game.
2. Download Windows `SteamSetup.exe` from store.steampowered.com and open it with the bottle's **Run…** button.
3. Japanese text shows as □□□? Stop the bottle's processes, then run `zsh scripts/setup-cjk-fonts.sh "<bottle name>"`.
4. Log in (paste with **control+V**; switch to English input if a code field ignores the keyboard).
5. Bottle settings: Graphics **DXVK**, **Launcher compatibility mode** on. Restart Steam.

## 3. Install and start the game once
Install it in Windows Steam, press Play, accept the Visual C++ prompt, choose a language, reach the title
screen, and quit. (The opening is black with only SKIP at this point — that is expected.)

## 4. Video fix
```
zsh scripts/build-video-wine.sh
zsh scripts/configure-video.sh
zsh scripts/make-launcher-app.sh
```

## 5. Play
Double-click **PUKEY.app** on your Desktop. It starts Steam, waits for login, starts the game with videos,
and closes Steam when you quit. Do not use Steam's Play button from now on.

Problems: see [TROUBLESHOOTING.md](TROUBLESHOOTING.md).
