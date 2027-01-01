# Afterlife

**Where games go when their console dies.**

Afterlife is a PlayStation 3 emulator that runs as a native app on a jailbroken PS5. It is built on [RPCS3](https://rpcs3.net) and on lavavex's [rpcs3-PS5](https://github.com/lavavex/rpcs3-PS5) port, with its own menu and many tools for playing and exploring the PS3 games you own.

Made by **StarOcean101**.

> [!CAUTION]
> **Experimental. Expect crashes, freezes and games that do not start.**
> It has been tested on one console with a small number of games. It is not supported by the RPCS3 team, so please do not report its problems to them. You use it, and a jailbroken console, at your own risk. Back up your saves.

> [!WARNING]
> **Source code only. Build it for your own console and do not share the finished app.**
> The licences of its parts do not allow the built `eboot.bin` to be passed on (see [Licences](#licences)). There are no games, firmware, keys or licence files here, and requests for them will be closed.

![Afterlife's title screen](screenshots/title.jpg)

![Afterlife's menu, with FINAL FANTASY XIII-2 selected](screenshots/menu.jpg)

**On this page:** [New in 1.01](#new-in-101) · [Screenshots](#screenshots) · [What it does](#what-it-does) · [Tested games](#tested-games) · [Developers' options](#developers-options) · [What you need](#what-you-need) · [Building it yourself](#building-it-yourself) · [Let GitHub compile it](#let-github-compile-it-for-you) · [First start](#first-start) · [Known problems](#known-problems)

## New in 1.01

Build 70, January 1, 2027. The first version after 1.0 (build 57).

> [!IMPORTANT]
> **1.01 has not been started on a console yet.** The newest build with results from a real PS5 is 59. Everything after it was tested on a PC only. If 1.01 gives you trouble, your previous version is still there: in Afterlife's own folder, delete `eboot.bin` and rename `eboot.bin.old` to `eboot.bin`.

**Fixed**

- Typing an address in **Memory and live cheats** no longer crashes.
- Two waiting threads that wake each other can no longer block for good.
- The emulator counts the 13 CPU threads a PS5 app really has, and not 16.
- Starting, stopping and changing games: several mix-ups between one game and the next. Restarting a game keeps its chosen settings.
- A save's backup is kept when it is the only copy left.
- The in-game menu no longer slows down the game behind it.
- Some uncompressed FINAL FANTASY XIII-2 textures looked scrambled in the file viewer.

**New**

- Textures of your own, or from PC mods, for FINAL FANTASY XIII-2: **Put in textures**, in the game's options. Its models' textures open in the viewer and can be copied out as DDS files.
- A map of where the console's memory is, and a switch that gives empty memory back after a game (**Settings > Afterlife > Memory**).
- Two more choices under **Settings > Advanced**: how many of the game's threads run at once, and the SPU block size.
- Much more in the log about speed: what the graphics thread and the SPUs spend their time on, every ten seconds.

**To try: speed tests.** In the in-game settings under **PS5 speed tests** there are 11 switches, all off. Some of them repair real faults, like a signal that a waiting SPU can miss (test 11), a timer that goes off too late (test 9), or mistakes with render targets (test 7). They stay off until they have proved themselves on a console. If you try them, please open an issue and say what changed.

## Screenshots

**On a real PS5** (photos of a TV, with builds before 1.0)

| Playing: FINAL FANTASY XIII-2 | The game's memory, live |
| --- | --- |
| ![A fight in FINAL FANTASY XIII-2](screenshots/ffxiii2-battle.jpg) | ![The memory page over the running game](screenshots/memory.jpg) |

![Storage: the size of every game](screenshots/storage.jpg)

**The menus** (drawn on a PC by the app's own menu code with example data, so the letters look a little different on the console and some button signs are missing)

| Settings: picture | Settings: on screen |
| --- | --- |
| ![Picture settings](screenshots/settings-picture.png) | ![On-screen settings](screenshots/settings-on-screen.png) |
| **Settings: Afterlife** | **A game's options** |
| ![Afterlife's own settings](screenshots/settings-afterlife.png) | ![The options of a game](screenshots/game-options.png) |
| **Installing packages** | **Finding a value in a game's memory** |
| ![The list of packages to install](screenshots/install-packages.png) | ![Finding a value in memory](screenshots/find-a-value.png) |

## What it does

**Playing**

- Plays disc games from a copy, and has experimental support for playing straight from the PS5's disc drive.
- Copies your own PS3 discs to the console and checks the copy against Redump's list.
- Installs packages (games, updates, DLC) from USB or from a folder, and shows in green which ones have their licence.
- Finds and downloads game updates, and lets you choose between the disc version and the updated one.
- Shows trophies as a real PS5 banner. They stay inside Afterlife: nothing is added to your PSN account.
- Can show the frame rate on screen in any game.

**Looking inside and changing things**

- Unpack a copied disc to a plain folder and play it from there, or switch back to the copy at any time.
- Browse the files of a copied disc, an unpacked game or a package (.pkg), and copy them out. Programs are decrypted on the way.
- Open them right there: pictures, sound, films, text and archives, including PS3 textures (GTF), PlayStation archives (PSARC), CRI archives (CPK) and the FINAL FANTASY XIII games' own archives (white_img) with their textures.
- Community game patches from RPCS3's list, switched on per game.
- Cheats while you play: search the game's memory (also starting from an Apollo save cheat), hold values, or use Artemis codes.
- Cheats for saves, in Apollo Save Tool's format.
- A mods folder for each game.
- Switches that a game's own developers left behind ([Developers' options](#developers-options)). FINAL FANTASY XIII-2 has 15 so far.

**Around it**

- A menu with game pages: artwork, versions, sizes, updates, DLC, saves and trophies.
- Updates itself from a folder on the console, or from your own private copy of this repository, where GitHub compiles it for you.
- Memory test, stutter recorder and a detailed log for finding problems.

PSN sign-in is off. Live cheats, memory tools and developer options are off during online play.

## Tested games

All on one PS5 with firmware 13.20, with builds up to 59. "Tested" means what was really tried, not that the whole game works.

| Game | Serial | How far it got | Speed |
| --- | --- | --- | --- |
| **FINAL FANTASY XIII-2** | BLUS30776, 01.06 | Many sessions of up to an hour: exploring, fights, saves, films, trophies, add-ons | About 30 fps in play, 27 to 29 in heavy scenes. About 55 in the menu |
| **Burn Zombie Burn!** | NPEB00059, 01.00 | One session of about 40 minutes | About 30 fps |
| **SOULCALIBUR V** | BLUS30736, 01.03 | Menus, films and fights, for some minutes each | 38 to 57 fps, mostly just above 50 (the game aims for 60) |
| **Hyperdimension Neptunia** | BLUS30701, 01.00 | Starts and runs. Only about a minute tried | 48 to 60 fps |
| God of War: Ascension | BCUS98232 | Disc copied. **Not started yet** | |
| STAR OCEAN: THE LAST HOPE INTERNATIONAL | | Disc copied. **Not started yet** | |

Any other game: unknown. If you try one, please open an issue and say how it went.

## Developers' options

Some PS3 games still have their makers' own test switches inside. Afterlife can turn them on while you play.

**FINAL FANTASY XIII-2 has 15**, for the disc version (01.00) and the last update (01.06):

- **You:** no damage for you, no damage for your party, strongest attacks, one hit staggers, ATB always full, synchro without end, always a first strike, the AI plays for you
- **Enemies:** no damage, strongest attacks
- **Drops:** normal items always, rare items always, always a monster crystal
- **Other:** status effects always land, play as a monster (experimental)

How to use them:

1. Save your game. Use a spare save slot for anything new.
2. In the game, press **Options** and the **touchpad** together to open Afterlife's menu, and choose **Memory and live cheats > Cheats**.
3. Press X on an option to switch it on or off.

Only **No damage: you** has been confirmed on a console so far, by changing its place in memory by hand (01.06). The others come from reading the game's program.

[`debug-packs/`](debug-packs) lists 32 options for each version, including a 60 fps mode and the makers' boot menu, and explains how to write a pack for another game. **Afterlife does not load those packs yet.** Until it does, the 15 above are the ones that work from the menu.

## What you need

- A jailbroken PS5 with homebrew support. Afterlife is developed on firmware 13.20 with kstuff-ng and ShadowMountPlus.
- An ELF loader on port 9021 for the disc copier, the trophy banner, and unpacking large games.
- A way to copy files to the console, such as an FTP server.
- The PS3 firmware file, `PS3UPDAT.PUP`, from playstation.com.
- **Your own games.** For DLC and downloaded games, also the licences from your own PS3.

## Building it yourself

This makes `eboot.bin`, the program itself, inside the app's folder `PPSA99300`.

You need a PC, or a virtual machine, with Ubuntu 24.04, about 20 GB of free space and an internet connection. The first build takes hours, because the compilers' tools are built too. Later ones take minutes.

Download this repository with **Code > Download ZIP** and unpack it, or clone it with git. Then open a terminal in its folder:

```bash
sudo build/setup-ubuntu.sh   # compilers and tools; it changes the default clang to version 18
build/build.sh               # everything else; the app ends up in work/rpcs3-PS5/dist/PPSA99300
```

When it is done, continue with [First start](#first-start). If you already have Afterlife, only `eboot.bin` is needed: put it in `/data/afterlife/update/` on the console, start Afterlife, close it, and open it again.

These patches give exactly the source that build 70 was compiled from. The two scripts themselves have not been run on an empty machine yet; if one stops, open an issue with its last lines.

What `build.sh` does, step by step, for other systems (the [rpcs3-PS5 README](https://github.com/lavavex/rpcs3-PS5#what-you-need) lists what they need):

**1. Get the port and its sources**

```bash
git clone https://github.com/lavavex/rpcs3-PS5.git
cd rpcs3-PS5
git checkout e98d749
tools/fetch-deps.sh
```

**2. Add Afterlife's changes.** `AFTERLIFE` is the folder with this repository.

```bash
git                        apply --index "$AFTERLIFE/patches/rpcs3-ps5.patch"
git -C src/rpcs3           apply --index "$AFTERLIFE/patches/rpcs3.patch"
git -C deps/PS5_PayloadSDK apply --index "$AFTERLIFE/patches/ps5-payload-sdk.patch"
git -C deps/PS5_Vulkan     apply --index "$AFTERLIFE/patches/ps5-vulkan.patch"
git -C deps/PS5_PayloadSDK commit -m "Afterlife's memory changes"
```

The commit is needed: the install script only takes committed files.

**3. Use the newer graphics driver**

```bash
export PS5_MESA_REVISION=75238ae4db3249803df3deeba47340f6de27962e
git -C deps/PS5_Mesa fetch https://github.com/mihawk-99/PS5_Mesa.git "$PS5_MESA_REVISION"
```

**4. Add the disc lists.** Download the two PlayStation 3 disc lists, normal and decrypted, from [redump.info](http://redump.info). Save them as `redump_discs.zip` and `redump_decrypted.zip` in `src/rpcs3/rpcs3/ps5/data/`. They hold names and fingerprints, not keys.

**5. Build.** The three helper programs need the payload SDK, so they come after the driver.

```bash
tools/install-sdk.sh
tools/build-driver-chain.sh
PS5_PAYLOAD_SDK="$PWD/deps/PS5_Vulkan/.deps/native/ps5-payload-sdk" src/rpcs3/rpcs3/ps5/helper/build.sh
tools/build-llvm.sh
tools/build-zlib.sh # before FFmpeg: PNG needs it
tools/build-libiconv.sh
tools/build-ffmpeg.sh
tools/update-config-database.sh
tools/build-rpcs3.sh
```

Do not run `tools/bootstrap.sh` or `tools/fetch-deps.sh` after step 2: they put the toolkit back to its original version.

The app is written to `dist/PPSA99300`.

| Folder here | What |
| --- | --- |
| `patches/rpcs3.patch` | Afterlife itself. Its own code ends up in `rpcs3/ps5/` |
| `patches/rpcs3-ps5.patch` | FFmpeg with all its readers, the app's name and icon |
| `patches/ps5-payload-sdk.patch` | Memory changes in the PS5 toolkit |
| `patches/ps5-vulkan.patch` | Lets the build choose the driver version |
| `debug-packs/` | Lists of developers' options, for a later version |
| `screenshots/` | The pictures on this page |

## Let GitHub compile it for you

> [!NOTE]
> This way is new and has never been run from start to end. Please report what goes wrong.

No computer needed. GitHub builds Afterlife in **your own private copy** of this repository, and Afterlife on your console downloads it from there.

1. Press **Use this template > Create a new repository** and choose **Private**. If that button is not there, use **+ > Import repository** at the top of GitHub with this page's address, and choose **Private**. In a public repository it refuses to compile, because anyone could download the finished app there.
2. In your copy, open **Actions > Compile Afterlife > Run workflow**. The first time takes hours, because the compilers' tools are built too. They are kept for the next time.
3. When it is done, your copy has a release. For the first installation, download `PPSA99300.zip` there and copy the folder `PPSA99300` to `/data/homebrew/`.
4. For updates on the console: make a fine-grained token on GitHub (**Settings > Developer settings**) for that one repository, with **Contents: read** and **Actions: read and write**. Write a file `github.txt` with two lines and copy it to `/data/afterlife/`:

   ```
   repository = YourName/YourCopy
   token = github_pat_...
   ```

   Then use **Settings > Afterlife > Updates from GitHub**. It can check for a new version, install it, and tell GitHub to compile the newest source.

Keep the token to yourself: it works like a password for that repository. Private repositories have a monthly allowance of free compile time; use beyond it is billed to your GitHub account.

## First start

1. Copy the built `PPSA99300` folder to `/data/homebrew/` and let ShadowMountPlus add it to the home screen.
2. Put `PS3UPDAT.PUP` in `/data/afterlife/`. It is installed at the next start, and you can delete it afterwards.
3. Put your games in place:

| Folder on the console | What goes in it |
| --- | --- |
| `/data/afterlife/games/` | Disc games |
| `/data/afterlife/pkg/` | Packages: games, updates and DLC |
| `/data/afterlife/artemis/` | Your own Artemis code files (`.ncl`) |
| `/data/afterlife/update/` | A new `eboot.bin`. Start Afterlife, close it, and open it again |

The first start of a game is slow, because its code and graphics programs are translated once and then kept.

## Known problems

- Few games have been tested: see [Tested games](#tested-games).
- Version 1.01 itself (build 70) has not been tested on a console yet: see [New in 1.01](#new-in-101).
- Textures put into FINAL FANTASY XIII-2 have been checked on a PC only.
- In SOULCALIBUR V the game leaves pictures out when drawing is late, so it looks less smooth while the fight keeps its speed.
- In FINAL FANTASY XIII-2, the health and battle bars sometimes appear white. The cause is not known yet.
- The first minutes of a new game can stutter while its graphics are being translated.
- Most of the developers' options have not been tried on a console.
- Updates from GitHub have not been tried on a console.

**Reporting a problem:** say which game, its serial (like BLUS30776) and version, and what you saw. Add a photo if it is about the picture. Attach `/data/afterlife/cache/RPCS3.log`, or `RPCS3-previous.log` if you have already restarted. Look through a log before you post it: it can contain names and addresses from your console.

## Credits

Afterlife stands on other people's work.

| Project | By | Used for |
| --- | --- | --- |
| [RPCS3](https://github.com/RPCS3/rpcs3) | The RPCS3 team and contributors | The PS3 emulator at the heart of it |
| [rpcs3-PS5](https://github.com/lavavex/rpcs3-PS5) | lavavex | RPCS3 as a native PS5 app |
| [PS5_Vulkan](https://github.com/mihawk-99/PS5_Vulkan), PS5_Mesa, PS5_LLVM, PS5_PayloadSDK | mihawk-99 | Graphics driver, code generator and toolkit |
| [Mesa and RADV](https://mesa3d.org) | The Mesa developers | The Vulkan driver those are made from |
| [ps5-payload-sdk](https://github.com/ps5-payload-dev) | John Törnblom and ps5-payload-dev | Building programs for the PS5 |
| [ps5-opengl](https://github.com/blackbearreloaded/ps5-opengl) | BlackBearReloaded | Shader compiler and C library |
| [PS5SX2](https://github.com/Swordpdf/PS5SX2) | Swordpdf | How an emulator's memory works on the PS5, and reading discs |
| PS5SX3 | Swordpdf and Phillow | The helper that shows the trophy banner |
| Crux2 | Press5elect | How the disc drive is reached |
| RPCS3-5 | owenksmith24-tech | How the drive behaves after rest mode |
| [Apollo Save Tool](https://github.com/bucanero/apollo-lib) | Bucanero and its cheat authors | Save cheats and their format |
| [WhiteBinTools](https://github.com/Surihix/WhiteBinTools) | Surihix and the LR Research Team | How the FINAL FANTASY XIII games keep their files |
| [Chronostasis](https://github.com/Princesseuh/chronostasis) | Princesseuh | How FINAL FANTASY XIII-2 keeps its textures and models |
| Artemis PS3 | Dnawrkshp and its code authors | The format of live codes |
| [RPCS3toArtemisPatches](https://github.com/DoSpamu/RPCS3toArtemisPatches) | DoSpamu | The code collection |
| [The Cutting Room Floor](https://tcrf.net) | Its members | How FINAL FANTASY XIII-2's debug mode is reached |
| Redump, [SerialStation](https://serialstation.com) | Their members | Disc lists, and names of games and add-ons |
| Shinonome font | Yasuyuki Furukawa and the /efont/ project | Letters for the developers' boot menu in the debug packs (public domain) |
| LLVM, FFmpeg, wolfSSL, DejaVu Sans and many libraries | Their authors | Everything in between |

IBM's public Cell manuals (Cell Broadband Engine Architecture and Programming Handbook) were used to check how the SPUs should behave.

Much of Afterlife's code was written with Claude, Anthropic's AI model, and with Astra, used through ChatGPT, directed and tested by StarOcean101.

## Licences

- `patches/rpcs3.patch` changes RPCS3 and is under **GPL-2.0-only**, like RPCS3, unless a file says otherwise. One part, the opening of FINAL FANTASY XIII saves in `ps5_save_codes.h`, is based on apollo-lib, which is GPL-3.0.
- `patches/rpcs3-ps5.patch`, `patches/ps5-payload-sdk.patch` and `patches/ps5-vulkan.patch` follow the projects they change (**GPL-3.0**).
- GPL-2.0-only and GPL-3.0 parts cannot be combined in an app that is given to others. That is why only the source is here.

PlayStation, PS3 and PS5 are trademarks of Sony Interactive Entertainment. FINAL FANTASY is a trademark of Square Enix. Afterlife is not connected with or approved by either company.
