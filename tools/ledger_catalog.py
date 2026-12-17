"""Extract translator candidates from Dustline's immediate-mode Ledger.

Run from any directory with Python 3.9+. No project import or gettext installation
is required. Literal field notes are in data rows as well as draw helpers, which
Godot's default tr() scanner cannot see. This review template is not an asset.
"""
import argparse
import ast
import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "review/pass/2.0.1/Ledger.pot"
TOKEN = re.compile(r'''"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|#.*$''')
UI = set("""
hud main hud_alert hud_plate menu_focus route profile reserve dispatch dispatch_aim lobby
catalog rehearsal wind ground fx ending field_notes field_offer field_perks field_refits
crew_cards lesson navigation quality game map coachwork spell_notes spells tutorial
window_controls benchmark_panel play practice overtime traffic training_desk shifts issue
bindings keyboard_desk field_cards ledger desk book commission roster_panel book_file portable tickets
definition duty site station register regional trade dispatch header roster
upper_contracts yard watch east_duty inland inland_watch last_watch west_duty opening_watch
screen story taps_ending first_card goals ultra roster_plan onboarding award credits
""".split())
STOCK = {"water", "diesel", "heating oil", "medicine", "scrap", "stamps"}
IGNORE = {"DUSTLINE", "MAIN 06", "UNKNOWN", "Node", "Node2D", "Control", "Timer", "CanvasLayer"}
LOWER = re.compile("^[a-z0-9_.:/-]+$")
FORMAT = re.compile(r"%[-+0-9.]*[sdfix]|%%")


def user_copy(text, path, line, start, end):
    """Keep words on plates and in data tables. Ignore technical identifiers."""
    clean = text.strip()
    if not clean or not re.search("[a-zA-Z]", clean):
        return False
    if re.search(r"(://|\.gd\b|\.png|\.wav|\.ogg|\.json|\.tres|\.t?scn|\.res|\.uid|\.txt|\.svg)", clean):
        return False
    if re.fullmatch(r"[A-Fa-f0-9]{6,8}", clean):
        return False
    before = line[:start].rstrip()
    after = line[end:].lstrip()
    if FORMAT.fullmatch(clean):
        return False
    if before.endswith(("Words.line(", "Words.count(", "Words.text(", "Words.caps(", "tr(")):
        return True
    if path.stem == "reserve" and text in STOCK and not after.startswith(":"):
        return True
    # Dispatch rows contain a human title, numbers, then a column of
    # one-letter traffic instructions. Assignments also occur in repairs
    # to the early lessons and the Infinite wave tables.
    if re.fullmatch(r"[A-Za-z /]+", clean):
        if re.match(r'^\s*\[\s*"[^"]+"\s*,(?:\s*[-0-9.]+\s*,)+\s*$', before):
            return False
        if re.search(r'formation"?\s*[:=]$', before):
            return False
        if re.search(r"[a-z][A-Z]|[rRbB]{4}", clean):
            return False
        if path.stem in {"east_duty", "west_duty", "shifts"} and not clean[0].isupper():
            return False
    if clean in IGNORE or ("_" in clean and " " not in clean):
        return False
    if before.endswith(("OS.has_feature(", "has_method(", "get_node(", "Color(", "push_error(", "print(", "assert(", ".call(", ".emit_signal(")):
        return False
    if len(clean) < 2 or not re.search("[a-zA-Z]", FORMAT.sub("", clean)) or re.fullmatch(r"%[0-9.+-]*[fdsi]", clean):
        return False
    if LOWER.fullmatch(clean) or re.fullmatch(r"[A-Z][a-z]+[A-Z].*", clean):
        return False
    if re.fullmatch(r"[A-Z][0-9]+", clean):
        return False
    if re.search(r"^[0-9.]+[a-z]+$|^--|^config/|^[a-z]:|^res:|=$|^tilt%d$", clean):
        return False
    return True


def collect():
    references = defaultdict(set)
    pairs = {}
    for path in sorted((ROOT / "src").rglob("*.gd")):
        source = path.read_text(encoding="utf-8")
        key = path.relative_to(ROOT).as_posix()
        if "/trims/" in key:
            continue  # compact traffic-order codes, never player labels
        table = path.stem in UI or "/maps/" in key or "/rules/" in key or "/line/" in key
        for number, line in enumerate(source.splitlines(), 1):
            if not table and not re.search(r"Words\.|\b(?:tr|label|menu_text|_line|_title|button|_wave|wave)\(",line):
                continue
            matches = [m for m in TOKEN.finditer(line) if not m[0].startswith("#")]
            for i, m in enumerate(matches):
                text = ast.literal_eval(m[0])
                if not user_copy(text, path, line, *m.span()):
                    continue
                if line[:m.start()].rstrip().endswith("Words.count("):
                    plural = ast.literal_eval(matches[i + 1][0])
                    if set(re.findall(r"{(.+?)}", text)) != set(re.findall(r"{(.+?)}", plural)):
                        raise ValueError(f"Plural fields differ at {key}:{number}")
                    pairs[text] = plural
                references[text].add(f"{key}:{number}")
    for plural in pairs.values():
        references.pop(plural, None)
    return references, pairs


def write_template():
    messages, pairs = collect()
    def quote(text):
        return json.dumps(text, ensure_ascii=False)

    content = [
        "# Dustline Ledger. Review literals in context before shipping a translation.",
        "# Keep labels such as L1, R3, F11 and the names in braces intact.",
        'msgid ""', 'msgstr ""',
        quote("Project-Id-Version: Dustline 2.0\n"),
        quote("MIME-Version: 1.0\n"),
        quote("Content-Type: text/plain; charset=UTF-8\n"),
        quote("Content-Transfer-Encoding: 8bit\n"),
        quote("Plural-Forms: nplurals=2; plural=(n != 1);\n")
    ]
    for text, references in sorted(messages.items()):
        content.append("")
        if "{" in text:
            content.append("#. Preserve named fields. Their order can change.")
        if FORMAT.search(text) or text.strip() != text:
            content.append("#. Check surrounding text. This may be a formatted fragment.")
        content += ["#: " + ref for ref in sorted(references)]
        content.append("msgid " + quote(text))
        if text in pairs:
            content += ["msgid_plural " + quote(pairs[text]), 'msgstr[0] ""','msgstr[1] ""']
        else:
            content.append('msgstr ""')
    names = (ROOT/"src/regional/line/book.gd").read_text(encoding="utf-8")
    stops = ast.literal_eval(re.search(r"(?m)^const NAMES\s*:?=\s*(\[.*?\])",names)[1])
    for key in stops + ["Ratchet","TRAINING","{count} stamp"]:
        if key not in messages:
            raise RuntimeError("Missing source message " + key)
    print(f"{len(messages)} translation candidates, {len(pairs)} plurals, {len(stops)} stop names")
    return "\n".join(content)+"\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Compare the candidate list with the saved review file")
    options = parser.parse_args()
    result = write_template()
    if options.check:
        if not OUT.exists() or OUT.read_text(encoding="utf-8") != result:
            raise SystemExit("Refresh the review list with python3 tools/ledger_catalog.py")
    else:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_bytes(result.encode("utf-8"))
