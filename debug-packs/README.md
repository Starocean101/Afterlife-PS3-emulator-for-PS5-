# Afterlife debug packs

Small files that bring back the developers' tools hidden inside PS3 games, for **Debug mode** in [Afterlife](https://github.com/Starocean101/Afterlife-PS3-emulator-for-PS5-), the PS3 emulator for the PS5.

> [!NOTE]
> Afterlife 1.0 does not read these packs yet. It has 15 of these options built in instead: start the game, then **Memory and live cheats > Cheats**. Every option marked **untested** has not been tried on a console.

## Games

| Game | Serial | Version | Options | State |
| --- | --- | --- | --- | --- |
| FINAL FANTASY XIII-2 | BLUS30776 | 01.00 (disc, without the update) | 32 | Untested |
| FINAL FANTASY XIII-2 | BLUS30776 | 01.06 (with the last update) | 32 | 1 tested, 31 untested |

## How it will work

1. In Afterlife, open the game's page and choose **Options > Debug mode**.
2. Afterlife looks here for a pack made for your exact version of the game, and offers to download it.
3. Choose what you want. Some options work at once; others need the game to be started again.

A pack made for one version never runs with another. **Use a spare save** for anything marked as changing your save or story. Debug mode is off during online play.

## What a pack is, and is not

A pack is a list: where something is in the game's memory, what to change it to, and what to call it in the menu. It may also hold our own replacement for something the developers took out, such as a font.

It does **not** contain any part of a game: no program, pictures, sound or text. You need your own copy of the game. Packs do not remove copy protection or unlock paid content, and packs that do will not be accepted.

## Adding a game

1. Read [FORMAT.md](FORMAT.md).
2. Put your pack in `packs/SERIAL/VERSION/pack.yml`.
3. Run `python3 check.py --write`. It lists mistakes, and writes `index.json` when there are none.
4. If you have your own decrypted copy of the game's program, also run `python3 check.py packs/SERIAL/VERSION/pack.yml EBOOT.elf`. It compares every place the pack changes. Never upload that program.
5. Open a pull request. Say what you tried on a real console; only that may be marked `tested`.

## Credits

- [The Cutting Room Floor](https://tcrf.net), for how FINAL FANTASY XIII-2's debug mode is reached.
- The debug font is made from the Shinonome font by Yasuyuki Furukawa and the /efont/ project (public domain).
- Afterlife and these packs: StarOcean101.

Not connected with or approved by Sony Interactive Entertainment or any game's publisher. Game names are trademarks of their owners.
