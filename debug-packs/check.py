#!/usr/bin/env python3
"""Checks every debug pack, and writes index.json (what Afterlife reads first).

  python3 check.py                     check all packs
  python3 check.py --write             also write index.json
  python3 check.py PACK.yml EBOOT.elf  also compare a pack with your own decrypted program

Needs PyYAML."""
import hashlib, json, pathlib, re, struct, sys
import yaml

ROOT = pathlib.Path(__file__).resolve().parent
KINDS = {"start", "switch", "number", "button"}
STATES = {"tested", "untested"}
RISKS = {"may-misbehave", "may-stop", "changes-save", "changes-story"}
KEYS = {"id", "page", "name", "about", "kind", "state", "risk", "needs", "not-with", "changes", "at", "bit", "unit", "normal", "choices", "when", "call"}


class Loader(yaml.SafeLoader):
    """Words like 60000000 or 418206E0 stay text; only plain numbers and 0x numbers become numbers."""


Loader.yaml_implicit_resolvers = {k: [(t, r) for t, r in v if t not in ("tag:yaml.org,2002:float", "tag:yaml.org,2002:int")]
                                  for k, v in yaml.SafeLoader.yaml_implicit_resolvers.items()}
Loader.add_implicit_resolver("tag:yaml.org,2002:int", re.compile(r"^(0x[0-9A-Fa-f]{1,8}|0|[1-9][0-9]{0,6})$"), list("0123456789"))


def is_number(v):
    return isinstance(v, int) and not isinstance(v, bool)


def words(path):
    """The program's loaded parts, as {start: bytes}"""
    d = path.read_bytes()
    if d[:6] != b"\x7fELF\x02\x02":
        sys.exit(f"{path}: not a decrypted PS3 program")
    at, count = struct.unpack(">Q", d[32:40])[0], struct.unpack(">H", d[56:58])[0]
    parts = {}
    for i in range(count):
        kind, _, off, va, _, size = struct.unpack(">IIQQQQ", d[at + 56 * i:at + 56 * i + 40])
        if kind == 1 and size:
            parts[va] = d[off:off + size]
    return parts


def check(path, program=None):
    bad, p = [], yaml.load(path.read_text("utf-8"), Loader)
    say = bad.append
    if not is_number(p.get("pack")) or p.get("format") != 1:
        say("format must be 1, and pack a number")
    if not re.fullmatch(r"PPU-[0-9a-f]{40}", str(p.get("program"))):
        say("program is not a program hash")
    if path.parent.name != p.get("version") or path.parent.parent.name != p.get("serial"):
        say("the folder must be packs/SERIAL/VERSION")
    files = {}
    for f in p.get("files", []):
        if not re.fullmatch(r"[A-Za-z0-9._-]+", f["file"]) or f["file"].startswith("."):
            say(f"{f['file']}: not a plain file name")
            continue
        file = path.parent / f["file"]
        data = file.read_bytes() if file.is_file() else b""
        if len(data) != f["size"] or hashlib.sha256(data).hexdigest() != f["sha256"]:
            say(f"{f['file']}: missing, or not the file the pack names")
        files[f["id"]] = f
    for extra in {x.name for x in path.parent.iterdir()} - {"pack.yml"} - {f["file"] for f in files.values()}:
        say(f"{extra}: not named in the pack")
    ids = [o.get("id") for o in p["options"]]
    if len(ids) != len(set(ids)):
        say("an id is used twice")
    buttons = False
    for o in p["options"]:
        err = lambda t, o=o: say(f"{o.get('id')}: {t}")
        if set(o) - KEYS:
            err(f"unknown {sorted(set(o) - KEYS)}")
        if not all(o.get(k) for k in ("id", "page", "name")) or o.get("kind") not in KINDS or o.get("state") not in STATES or o.get("risk", "may-stop") not in RISKS:
            err("id, page, name, kind, state or risk is missing or unknown")
            continue
        for other in o.get("needs", []) + o.get("not-with", []):
            if other not in ids or other == o["id"]:
                err(f"no other option is called {other}")
        for other in o.get("not-with", []):
            if other in ids and o["id"] not in p["options"][ids.index(other)].get("not-with", []) :
                err(f"{other} does not say not-with {o['id']} in return")
        kind = o["kind"]
        if kind == "start":
            if not o.get("changes"):
                err("has no changes")
            for c in o.get("changes", []):
                if not is_number(c.get("at")) or c["at"] % 4 or not all(re.fullmatch(r"[0-9A-F]{8}", str(c.get(k))) for k in ("was", "now")):
                    err(f"a change needs at (in fours), was and now (8 digits): {c}")
                    continue
                if c.get("high-half-of", None) not in (None, *files):
                    err("high-half-of names no file")
                if program is not None:
                    got = next((b[c["at"] - va:c["at"] - va + 4].hex().upper() for va, b in program.items() if va <= c["at"] < va + len(b)), "nothing")
                    if got != c["was"]:
                        err(f"{c['at']:#x} holds {got}, not {c['was']}")
        elif kind == "button":
            buttons = True
            if not is_number(o.get("call")) or o["call"] % 4 or o.get("when") != "field":
                err("a button needs call, and when: field")
        else:
            if not is_number(o.get("at")) or o["at"] % 4:
                err("needs at, in fours")
            if kind == "switch" and not (is_number(o.get("bit")) and 0 <= o["bit"] < 32):
                err("needs bit, 0 to 31")
            if kind == "number" and o.get("normal") not in o.get("choices", []):
                err("normal must be one of the choices")
    if buttons and not is_number(p.get("toc")):
        say("buttons need the program's toc")
    # Two options that can be on together must not change the same place differently
    starts = [o for o in p["options"] if o.get("kind") == "start"]
    for i, a in enumerate(starts):
        for b in starts[i + 1:]:
            if b["id"] in a.get("not-with", []):
                continue
            for c in a.get("changes", []):
                if any(c["at"] == e["at"] and c["now"] != e["now"] for e in b.get("changes", [])):
                    say(f"{a['id']} and {b['id']} change {c['at']:#x} differently")
    return p, bad


def main():
    args = [a for a in sys.argv[1:] if a != "--write"]
    program = words(pathlib.Path(args[1])) if len(args) == 2 else None
    paths = [pathlib.Path(args[0]).resolve()] if args else sorted(ROOT.glob("packs/*/*/pack.yml"))
    index, wrong = [], 0
    for path in paths:
        p, bad = check(path, program)
        print(f"{p.get('game')} {p.get('serial')} {p.get('version')}: {len(p['options'])} options, " + ("good" if not bad else f"{len(bad)} mistakes"))
        for b in bad:
            print("  -", b)
        wrong += len(bad)
        index.append({"program": p["program"], "serial": p["serial"], "version": p["version"], "game": p["game"], "pack": p["pack"],
                      "path": path.relative_to(ROOT).as_posix(), "size": path.stat().st_size, "sha256": hashlib.sha256(path.read_bytes()).hexdigest()})
    if wrong:
        sys.exit(1)
    if "--write" in sys.argv and not args:
        (ROOT / "index.json").write_text(json.dumps({"format": 1, "packs": index}, indent=2, ensure_ascii=False) + "\n", "utf-8")
        print("index.json written")


main()
