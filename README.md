# pukey-on-mac

Play **PUKEY GODDESS SHOT TRICK** (Steam, Windows only) on an Apple Silicon Mac with the free
[Whisky](https://github.com/frankea/Whisky) community fork — including the in-game videos.

> **Unofficial.** This is not supported by the developer (Alliance Arts) or by Valve. Use at your own risk.
> No game files are modified, extracted or redistributed. You need your own Steam copy of the game.

This repository was written so that **an AI assistant can walk a non-programmer through the whole setup**.
The author is not a programmer and got the game running by chatting with Claude.
The story of how it went (in Japanese): [note article](https://note.com/nine_shell/n/n7e203a8f7e91)
If you use Claude, ChatGPT or another assistant that can read GitHub, point it at this repository and ask:

> Read this repository (start with AGENTS.md) and help me set up PUKEY GODDESS SHOT TRICK on my Mac the same way.

## Result on the author's Mac (2026-12-17)

| | |
|---|---|
| Mac | MacBook Air, Apple M4 (10-core), 16 GB |
| macOS | 27.2.1 |
| Xcode | 27.2 |
| Whisky | frankea/Whisky @ `3abfbae945e3400caaa13cf2e78fe5a187a1405b`, Wine 11.0 |
| Graphics | DXVK |
| Game | Steam App ID 4150720, Ver. 1.0.1 (build 27263398) |
| Status | Opening and in-game videos play; finished a full run to an ending. The known "freezes after the first drink" issue did not happen (under a 1-second hitch). |
| Settings | 30 FPS, 1280×832 keeps a fanless MacBook Air reasonably cool. |
| AI | Claude Opus 5.5 (Claude desktop app, Code tab), medium effort throughout |

> **About the scripts:** on the author's Mac every step was run by hand (with the AI) and worked as described above.
> The scripts in `scripts/` were written afterwards from that session. They were syntax-checked and their detection and
> config-writing parts were tested, but a full from-scratch run on a clean Mac has not been done yet. If a step fails,
> your AI assistant can follow [docs/SETUP.md](docs/SETUP.md) and AGENTS.md manually.

## How it works (short)

1. **Whisky** (community fork) is built from source. Windows Steam is installed in a bottle; the game is installed from there.
2. The game's videos need H.264 decoding that Wine does not hand over correctly. A **patched `winegstreamer.dll`**
   (Wine 11.0) plus a standalone **GStreamer 1.26.11** runtime fix that. The patched DLL goes into a
   **private copy** of Whisky's Wine — Whisky itself stays untouched.
3. Two lines in the game's user config (`Engine.ini`) select the video output path the patch supports.
4. The game is started with the private Wine (not from Steam's Play button). A small **launcher app**
   does it with one double-click and closes Steam afterwards.

## Files

| File | What it is |
|---|---|
| [AGENTS.md](AGENTS.md) | Instructions for an AI assistant guiding a non-programmer (read this first if you are an AI) |
| [docs/SETUP.md](docs/SETUP.md) | Step-by-step guide for humans |
| [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md) | Every problem the author actually hit, and the fix |
| `scripts/build-whisky.sh` | Build Whisky at the tested commit |
| `scripts/build-video-wine.sh` | GStreamer runtime + patched DLL + private Wine copy |
| `scripts/configure-video.sh` | Write the `Engine.ini` video settings (with backup) |
| `scripts/launch-pukey.sh` | Start the game with the video setup |
| `scripts/make-launcher-app.sh` | Create the one-click launcher app on the Desktop |
| `scripts/setup-cjk-fonts.sh` | Optional: fix Japanese "□□□" text in Windows Steam |
| `patches/pukey-video.patch` | The Wine 11.0 patch (LGPL, see header) |
| `.claude/skills/pukey-on-mac/SKILL.md` | The same guidance packaged as a Claude Code skill |

## Credits

- **kentoo1** — [MacのWhiskyで『PUKEY GODDESS SHOT TRICK』を遊ぶ](https://zenn.dev/kentoo1/articles/0f1d40277a808f) (Zenn, 2026-12-09).
  The whole approach (Whisky fork, patched winegstreamer, GStreamer runtime, `Engine.ini` settings, launch environment)
  comes from this article. The patch is reproduced with attribution; the scripts here are rewrites based on its steps. Thank you.
- [Jfishin/winevideo](https://github.com/Jfishin/winevideo) — the original Wine video patches the fix adapts.
- [frankea/Whisky](https://github.com/frankea/Whisky) (community fork of Whisky), [Wine](https://www.winehq.org/), [DXVK](https://github.com/doitsujin/dxvk), [GStreamer](https://gstreamer.freedesktop.org/).

## Game guidelines

PUKEY GODDESS SHOT TRICK © Alliance Arts Inc. Please follow the official
[fan-work guidelines](https://alliance-arts.co.jp/news-detail/2793/) — for example: do not publish the endings as-is,
mark spoilers, and do not use official assets to train generative AI. This repository contains no game assets.

## License

- Scripts and documentation: MIT (see [LICENSE](LICENSE)).
- `patches/pukey-video.patch`: GNU LGPL 2.1 or later, same as Wine (full text in [COPYING.LIB](COPYING.LIB)).
