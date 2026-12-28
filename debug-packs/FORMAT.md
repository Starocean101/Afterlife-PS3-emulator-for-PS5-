# The pack format, version 1

One YAML file for one version of one game: `packs/SERIAL/VERSION/pack.yml`. Files it needs lie beside it.

## Top of the file

| Key | What |
| --- | --- |
| `format` | `1` |
| `pack` | The pack's own version. Raise it with every change |
| `game`, `serial`, `version` | For people. Serial and version must match the folders |
| `program` | The program's hash as Afterlife and RPCS3 write it in the log (`PPU-` and 40 characters). **This decides whether the pack is used** |
| `toc` | The program's table address. Only needed for buttons |
| `by`, `thanks` | Credits |
| `files` | Our own files to put in the game's memory: `id`, `file`, `size`, `sha256`, `align` |
| `options` | The list below |

## Options

Every option has `id`, `page` (its heading in the menu), `name`, `kind` and `state` (`tested` or `untested`). It may have `about` (one line), `needs` and `not-with` (lists of ids; `not-with` must be written on both sides) and `risk`:

| Risk | Afterlife should |
| --- | --- |
| `may-misbehave` | Show it beside the option |
| `may-stop` | Warn that the game may stop |
| `changes-save` | Ask first, and offer a copy of the save |
| `changes-story` | The same, and say that story progress changes |

There are four kinds:

| Kind | What it does | Its keys |
| --- | --- | --- |
| `switch` | Holds one bit on or off while the game runs | `at`, `bit` (0 is the lowest) |
| `number` | Holds a whole number | `at`, `choices`, `normal`, `unit` |
| `button` | Calls one of the game's own functions, once. The function must take no parameters | `call`, `when: field` |
| `start` | Changes the program before it starts | `changes` |

A `change` is `at` (address), `was` and `now`: eight hexadecimal digits each. With `high-half-of: ID`, the upper half of that file's address in memory is put in the lower half of `now`.

## What Afterlife must do

- Use a pack only if `program` is exactly the running program's hash.
- Check `size` and `sha256` of the pack against `index.json`, and of every file against the pack.
- Apply a `start` option completely or not at all. If any `was` differs from what is in memory, apply none of it and say so.
- Write only inside the game's own memory, and take only plain file names, without folders.
- Refuse a format, kind or key it does not know.
- Keep everything off at first, and off during online play.

`index.json` lists all packs and is written by `check.py --write`.
