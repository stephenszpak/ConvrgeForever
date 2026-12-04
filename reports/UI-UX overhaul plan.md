# ConvrgeForever UI/UX overhaul: research and plan

What popular addons do with their interfaces, what's wrong with ours right now (from the in-game screenshots), and a list of changes in priority order. The goal is a window that a new player can use in a minute, with depth underneath for people who want to tune everything.

---

## 1. What the big addons do

| Addon | What works in its UI | What to take |
|---|---|---|
| **EllesmereUI** (already our skin source) | One window (`/eui`) with a **search box** over every option. Sidebar of modules, each module standalone. Options laid out in **two-slot rows** (`DualRow`) so pages look tidy. Profile import/export lets you pick **which modules** go in the string. Third-party addons add their own sidebar group. | Search. Two-column rows as the default layout. Per-module profile export. Registering as a section inside EUI's own window when it's installed. |
| **ElvUI** | Huge Ace3 options tree. Often called cluttered, but it has a few good ideas: **`/moveui` mode** that shows every movable frame at once with a grid, and a first-run **install wizard** that sets sensible defaults in a few clicks. | One "Unlock all" mode for every frame we draw (Gold widget, Gear bar, BG bars, Fishing info line). A short first-run wizard. |
| **Details!** | The main window is minimal; everything is one click away. **Hover a bar for a breakdown tooltip**, click for a full breakdown window. Segment picker for "current / last / overall". Recently rebuilt its breakdown window and tooltips. | Our Gold widget already does hover/click well. Copy the segment picker idea: **This session / Today / Last 7 days / All time** on the Gold pages. |
| **Plater** | 500+ settings, tabs per area, and **profiles shared as import strings** (usually via Wago). Mod/script authors get typed option widgets (toggle, number, color, list). | Import/export strings for kits (Consumables), gear sets and BG layouts so players can share them in guild Discord. |
| **BigWigs** | Two levels: **global look** (bars, messages) and **per-encounter toggles** for each ability, including per-ability sound. | Same split for us: a module's "Appearance" vs. its "Behaviour". Per-row toggles in lists (each slayer type, each consumable) instead of global switches. |
| **WeakAuras** | Left list of things, right pane of their options; new users start from **templates**. | "Start from a preset" is exactly what Consumables already does with class kits. Do the same for Gear sets ("AoE trinket", "Fire resistance", "Farming") and Gold widget layouts. |
| **Leatrix Plus** | Every feature is a **checkbox with a small cog next to it**. The checkbox turns it on; the cog opens only that feature's settings. Pages stay short. | The single best pattern for our General page and for "Extras"/"Options" tabs. |
| **Baganator / Syndicator** | Easy single view by default, categories for people who want them. Item search that understands more than names. | Simple by default, detail on demand. Stash could get an item search box with filters (character, ruleset, bank/bags). |
| **Gold trackers** (Gold Digger, GoldMeter, ForeverSessionGold, Allemano Ledger) | **Compact mode** showing only profit, gold/hr and time, with a choice of which metrics show. **Pause/resume** so AFK time doesn't skew gold/hr. | Choose-your-metrics on the Gold widget, and a pause button. |
| **Edit Mode libraries** (LibEditMode, Edit Mode Expanded, DandersMover, PrecisionEdit) | Let addon frames move in Blizzard's own **Edit Mode**, with grid snap, nudge keys and typed coordinates. | If WoW Forever's Edit Mode accepts them, register our movable frames there; if not, build our own unlock mode with snap + arrow-key nudge. |
| **Forever SettingsSearch** | One search across the game's options and other addons' panels, but it **can't see addons with their own window unless they use AceConfig**. | Either expose our options as an AceConfig table (so this search finds them) or at least have our own search. Players on Forever already expect search. |

Sources are listed at the end.

---

## 2. What the screenshots show today

The window already has a clean base (sidebar + tabs, EUI theming, consistent widgets). Most problems are about **space and text**:

1. **Text cut off everywhere.** `W.Text` sets `SetWordWrap(false)` and lists use fixed column widths in a fixed 730×540 window, so:
   - General: every module description ends in "...".
   - Consumables: Status column reads "Missing, none in b".
   - Gear → Slayer: the intro line ends "Pick a type, th...", and the two checkboxes at the bottom **overlap** ("...slayer ■rrBar glows").
2. **The window can't grow.** No resize grip and no scale option, so long lists get 10–14 rows and need scrolling even on large screens.
3. **Readability on bright zones.** On Tanaris sand the EUI panel color is light and translucent; grey secondary text (0.55) nearly disappears. In the Slayer shot a nameplate draws over the window.
4. **Sidebar has no signal.** Off modules are greyed but look the same as a page that's just unselected; nothing says "3 items missing" or "in queue". No icons.
5. **Status by color only.** Red "Missing", yellow "Short", green "+4s" are the only cue. Hard for colour-blind players, and red is used for both "bad" and "spent".
6. **Numbers controls are clunky.** Width/Height/Carry use `- 220 +` steppers; you can't type a value or drag.
7. **Turning a module on needs a reload**, and the page just says so.
8. **Section rows inside lists** (Flask, Elixirs, Food...) look like data rows; the `x` remove button sits right next to a red status, reading like "close this error".
9. **Settings and data share a page.** Consumables "Raid kit" mixes two account options, a spec picker, a raid picker and the table. Slayer mixes table, teaching, and two options at the bottom.

---

## 3. Design principles for the overhaul

1. **Every page answers one question first.** "What am I missing for the raid?", "How much did I make?", "What do I have for Naga?". Put that answer at the top in big type; details below.
2. **Simple by default, detail on demand.** Three layers:
   - *Glance*: the HUD widgets and the sidebar badges.
   - *Use*: the main tab of each module.
   - *Tune*: settings behind a cog or a "Settings" tab, with an **Advanced** toggle that reveals the rarely-needed options.
3. **Never truncate silently.** Wrap, or truncate with the full text in a tooltip.
4. **Text plus color plus icon** for every status.
5. **Same layout grammar on every page**: summary cards → main list → actions bar at the bottom → settings elsewhere.
6. **Say "ruleset", not "realm"**, everywhere players read it.

---

## 4. Ideas, by area

### 4.1 Window shell

- **Resizable** (grip in the bottom-right, min 730×540, saved per account) and a **scale** slider. Lists take the extra height: `W.List` computes `nRows` from its height instead of a fixed count.
- **Opacity** slider for the background, defaulting to near-opaque. Strata `DIALOG` so nameplates can't draw over it.
- **Search box** at the top of the sidebar. Typing filters to matching settings across all modules, shows them as a flat list "Gear › Options › Bar glows when...", and clicking one jumps to the page and flashes the row. Implementation: widgets register a label + section + page when created (`W.Check`, `W.Choice`, `W.Stepper` already receive a label), so a search index is cheap.
- **Sidebar badges and icons**:
  - A small icon per module (Stash = bag, Fishing = pole, Gold = coin...; game icons via `SetTexture(fileID)`).
  - A status dot: green running, grey off, yellow "reload to apply".
  - A count badge where it matters: Consumables "3" missing, BG Timers "queued", Gear "set on".
  - Off modules move to a collapsed "Off" group at the bottom of the sidebar.
- **Breadcrumb / title** on each page header ("Consumables · Raid kit · Elemental") so screenshots and help questions are unambiguous.
- **Remember** the last section and tab between sessions.
- **Escape** goes back one level (closes a dialog, then the window).

### 4.2 Home / General page → "Dashboard"

Replace the checkbox list with **module cards** in a two-column grid (EUI's two-slot rows):

```
┌ Stash ───────────── [on] ⚙ ┐  ┌ Gold ────────────── [on] ⚙ ┐
│ 12 characters · 3 rulesets │  │ -5g 70s this session        │
│ Item counts in tooltips    │  │ -6g 86s / hr · 49m          │
└────────────────────────────┘  └─────────────────────────────┘
┌ Consumables ─────── [on] ⚙ ┐  ┌ Fishing ─────────── [off]   ┐
│ Elemental · Onyxia         │  │ Double-click cast, lures,   │
│ 6 missing, 2 short   Fix ▸ │  │ pole swap, zone guide       │
└────────────────────────────┘  └─────────────────────────────┘
```

- The toggle is the Leatrix-style switch; the cog opens that module's settings.
- Each running card shows **one live line** (its glance value) and a primary action.
- Off cards show the full description (wrapped), so turning things on is informed.
- "Reload to apply" becomes a bar across the top of the window with a **Reload now** button, only when something is pending. Where a module can start without a reload (anything that only registers events), start it right away.
- Appearance (accent, opacity, scale, minimap button, font size) moves to its own **Appearance** tab.
- **Profiles** tab (advanced): export/import a string for the whole addon or chosen modules (EUI's pick-modules approach), reset a module to defaults.

### 4.3 Shared widgets (`Core/Widgets.lua`)

- `W.Text`: add a `wrap` option and a helper that sets a tooltip with the full text whenever the string is truncated (`fs:IsTruncated()`).
- `W.List`:
  - Optional **icon column** (item icons for Consumables, Stash, Slayer; class icons for characters).
  - **Group header rows** with their own style (small caps, accent, no stripe), collapsible.
  - **Sortable headers** (click to sort, arrow shows direction).
  - **Flexible column**: one column takes the leftover width so it stretches when the window grows.
  - **Status pills**: a small rounded label with icon + text ("✕ Missing", "! Short 5", "✓ Ready") instead of coloured text.
  - Per-row action buttons appear on hover only, with a tooltip ("Remove from kit").
- `W.Slider`: drag + type-in value, with min/max and step; replaces `Stepper` for width/height/scale. Keep `Stepper` for small counts like Carry.
- `W.Dropdown`: for choices with more than ~4 options (raids, styles, specs on hybrid classes) so button rows don't overflow.
- `W.Card`: bordered summary box with big value + caption (the Gold page already has four; make them a widget).
- `W.InfoIcon`: a small "?" that shows a tooltip, instead of long help paragraphs under pages.
- `W.Toast`: in-window confirmation ("Set saved", "Copied") that fades.
- `W.Empty`: empty states with an icon, one sentence and an action button ("No Elemental items yet. **Scan bank**").
- `W.Confirm`: a small confirm dialog for destructive actions (Reset session, Forget character).
- Keyboard: Tab between edit boxes, Enter confirms dialogs.

### 4.4 Per module

**Stash**
- Search box on the page: item name/link/ID, results grouped by character with bag/bank/Warband columns and a total.
- Filters as chips: ruleset, faction, "this character only".
- Character list with class color, level, last seen, gold, and a delete button behind a confirm.

**Gold**
- Segment picker: **Session / Today / 7 days / All**.
- Pause/resume button (and auto-pause after N minutes AFK, advanced).
- Widget layouts: *Compact* (net + per hour), *Standard* (today's line), *Detailed* (adds zone and top source). Checkboxes for which values show.
- Earned vs. spent as two bars per source instead of two columns of text; sort by either.
- Sign and colour consistent: `+` green for income, `−` red for spending, everywhere including the tooltip.
- Zones tab: a "best zones per hour" ranking with minimum time played so 2-minute visits don't top it.

**Consumables**
- Top of the page answers "Am I ready?": a big pill "Ready" / "6 missing · 2 short", the selected spec and raid as dropdowns next to it.
- Item icons in the list; group headers styled as headers.
- Status column wide enough, or pills: "Missing" (none anywhere), "In bank 4", "On alt 6", "Short 5", "Ready".
- Actions bar: **Shopping list ▸**, **Withdraw from bank** (when the bank is open), **Reset to preset**.
- Ready check reminder and tooltip line move to a Settings tab.
- Share kit: export/import string (guild raid leaders can hand out a kit).

**Gear**
- Sets tab: a card per set with its icon, kind, slots covered, and restore rule as readable text ("Comes off after combat").
- Slayer tab:
  - Fix overlap: the two options move to Options; teach buttons sit in a "Target" box showing the current target, its recognised type and how it was recognised (taught / creature type / name).
  - Rows show the best multiplier and where items are ("2 in bags, 1 in bank, 1 on Alt-ruleset").
  - Hide types with nothing yet behind a "Show all types" toggle.
- Bar: right-click menu (sets, lock, hide, settings) instead of modifier-click combos; keep modifiers for advanced users.

**BG Timers**
- Already tidy. Add a **Test bars** button that shows fake bars while unlocked so players can style without queueing.
- Colors row: label each swatch below, and add a "Use EUI faction colors" option if EUI exposes them.
- Long help paragraph → `?` tooltips per option.

**Fishing / Carrot / LFG** (off in the screenshots)
- Same card + cog treatment; pages follow the summary → list → actions grammar.

### 4.5 Everything we draw on screen

- **One unlock mode** (`/cf unlock` and a button on Appearance): shows every movable frame (Gold widget, Gear bar, BG bars, Fishing line) with a name label, grid, snapping to screen edges/centre and each other, arrow-key nudge, and right-click → reset.
- Try registering with Blizzard Edit Mode via LibEditMode first if WoW Forever supports it; fall back to our own mode.
- Per-frame **scale** and **show when** conditions (always / out of combat / in instances / never) as an advanced option.

### 4.6 For advanced users

- **Advanced toggle** per page (or one global) that reveals the extra options, so beginners see half as much.
- **Slash command list** inside the window (`/cf help` content on an About page), each with a copy button.
- **Keybinds page** listing our bindings with click-to-bind.
- **Data broker (LDB) feed** for Gold and Consumables so Titan Panel / ElvUI datatexts can show them.
- **AceConfig options table** (optional): lets Forever SettingsSearch and other tools see our settings. Only worth it if it doesn't replace our own window.
- **Debug** section: module state, last errors, a "copy diagnostics" box for bug reports.

---

## 5. Suggested order

| # | Change | Why first | Size |
|---|---|---|---|
| 1 | Fix truncation and overlap (wrap, tooltips on truncated text, Slayer bottom row, Consumables status width) | Visible bugs | S |
| 2 | Resizable window + scale + opacity; lists fill height | Makes every page better at once | M |
| 3 | Widget pass: Slider, Dropdown, Card, status pills, group headers, icon column, info icon | Needed by everything below | M |
| 4 | Dashboard General page with module cards, reload bar, Appearance tab | First thing every player sees | M |
| 5 | Sidebar icons, status dots and badges; off modules grouped | Glance layer | S |
| 6 | Settings search | Biggest win for "detailed" users | M |
| 7 | Per-module passes: Consumables, Gold, Gear/Slayer, Stash | One PR each | M each |
| 8 | Unified unlock mode with snapping and test bars | Moving frames is a common pain | M |
| 9 | Profiles / import-export strings, LDB feeds, keybinds page | Power features | M |

Items 1 and 2 are small enough to do right away and need no design decisions.

---

## Sources

- [EllesmereUI on CurseForge](https://www.curseforge.com/wow/addons/ellesmereui), [EllesmereUI on GitHub](https://github.com/EllesmereGaming/EllesmereUI), [EllesmereUI for MoP (searchable options window)](https://www.curseforge.com/wow/addons/eui4mop), [EUI Tweaks](https://www.curseforge.com/wow/addons/eui-tweaks), [EllesmereUI Extra Tools](https://www.curseforge.com/wow/addons/ellesmereui-extratools)
- [ElvUI Addon Guide (Warcraft Tavern)](https://warcrafttavern.com/wow/guides/elvui-addon-guide), [PCGamesN best WoW addons](https://www.pcgamesn.com/world-of-warcraft/best-wow-addons)
- [Details! Damage Meter guide](https://warcrafttavern.com/wow/guides/details-damage-meter-addon-guide), [Details! changelog](https://www.curseforge.com/wow/addons/details/files/7895022), [Peelometer](https://www.curseforge.com/wow/addons/peelometer-damage-meter)
- [Plater Nameplates](https://www.curseforge.com/wow/addons/plater-nameplates), [Plater profile guide](https://wowdocs-7046f3.gitlab.io/profiles/03-plater-profile)
- [BigWigs settings guide](https://noobtoboss.com/?p=6931), [BigWigs on CurseForge](https://www.curseforge.com/WoW/addons/bigwigs)
- [Leatrix Plus](https://www.curseforge.com/wow/addons/leatrix-plus/files/8536716), [Baganator](https://curseforge.com/wow/addons/baganator)
- [Forever SettingsSearch](https://www.curseforge.com/wow/addons/forever-settingssearch), [AceConfig-3.0 options tables](https://www.wowace.com/addons/ace3/pages/)
- [Gold Digger](https://www.curseforge.com/wow/addons/gold-digger), [GoldMeter](https://www.curseforge.com/wow/addons/goldmeter), [ForeverSessionGold](https://www.curseforge.com/wow/addons/foreversessiongold), [Allemano Ledger](https://www.curseforge.com/projects/1719167), [MoneyLooter](https://www.curseforge.com/wow/addons/moneylooter)
- [LibEditMode](https://www.curseforge.com/wow/addons/libeditmode), [Edit Mode Expanded](https://www.curseforge.com/wow/addons/edit-mode-expanded), [DandersMover](https://www.curseforge.com/wow/addons/danders-mover), [PrecisionEdit](https://www.curseforge.com/wow/addons/precisionedit/files/8245104), [MoveAny](https://www.curseforge.com/wow/addons/moveany), [LibEQOL](https://www.curseforge.com/wow/addons/libeqol/files/7960734)
