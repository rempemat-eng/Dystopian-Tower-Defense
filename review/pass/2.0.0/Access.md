# Keyboard access and text preparation

## Playing without a mouse

- Hold **Shift** and tap or hold an **arrow** to move the chalk sight. **Shift + Enter** uses the marked point for placement, wreck collection, selection or an aimed spell. It uses the normal ground checks and price. A held Enter never repeats the action. If the sight is hidden the first Shift + Enter shows it without buying or starting a wave.
- Unmodified arrows still pan the map. The real pointer takes over on movement. The keyboard sight keeps the bars visible while in use. Settings shows the two shortcuts under Accessibility.
- **Tab** and **Shift + Tab** step through controls in reading order. The two-tone focus border stays visible against dark steel and pale paper. In Training, **Up / Down** browse crews and **Left / Right** inspect ranks and spells before purchase. Field guide search accepts typed characters from the current keyboard layout and uses the displayed name.

## Checks

The survey test drives both real input controllers at all 16 stops at Fit and Play, across all three tilts. Its 960 checks cover keyboard placement, price, occupied ground, repeat suppression, stale pause frames and pointer takeover. The menu test includes all 16 Ultra contracts, both tab directions, four window sizes, three interface scales and three text settings. All 2,088 layouts passed, with 799,058 checks. See [Reading the line](Accessibility/README.md) for the caption, colour and motion checks and [Key bindings](Keyboard/) for remapping. The text test includes a temporary dictionary, reordered fields, the missing-field fallback, native digits, non-ASCII search, word wrapping and keyboard-only selection. The Guide and Training suites passed separately.

From the project root run each test with `godot --headless -s` and one of these paths.

- `test/access_text_test.gd`
- `test/access_survey_test.gd`
- `test/menu_grid_test.gd`
- `test/frontier/line/card_ui_test.gd`
- `test/frontier/line/training_desk_test.gd`

## Translation handoff

Run `python3 tools/ledger_catalog.py` after final copy edits. It recreates [Ledger.pot](Ledger.pot) under review from source literals with file and line references. Run `python3 tools/ledger_catalog.py --check` to catch drift. The template is outside the exported game. English remains the only supplied language.

Use `Words.text` before measuring new Ledger labels, `Words.line` for complete sentences with movable named fields, and `Words.count` for plurals. Preserve identifiers, keycaps and every field in braces. A missing field falls back to the English sentence so prices and names stay visible. Only an installed catalogue for the current language activates translated output and TextServer number shaping. Default play and the benchmark retain English digits and the existing number formats.

Before shipping another language, review candidates against the source. Some older messages are assembled from fragments and still need conversion to named templates. Supply a matching PO file through Godot's translation list, cover every required glyph and rerun the layout suite in that locale. No translated release, right-to-left layout, screen reader or physical Mac keyboard was tested. The guided practice sequence retains its own controls.
