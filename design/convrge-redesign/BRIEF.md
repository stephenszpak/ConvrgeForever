# ConvrgeForever UI redesign: build brief

The mockups are in `mockups/`. Look at the `.png` of a screen first, then read its `.html` for exact sizes, colors and wording. They are drawings: don't copy their code. The repository's own `CLAUDE.md` rules still apply; where this brief says otherwise about looks, the brief wins.

| Mockup | What it is | Where the code is |
|---|---|---|
| `Main` | Home and the window frame | `Core/Window.lua`, `Core/Home.lua` |
| `Combat` | A settings page (Threat tab) | `Core/Cards.lua`, `Modules/HUD/Threat.lua` |
| `Paladin` | A settings page (Reminders tab) | `Core/Cards.lua`, `Modules/Class/` |
| `Modules` | The Modules page | `Core/General.lua` |
| `Classes` | The accent for every class | `Core/Widgets.lua` (`W.Accent`) |
| `Dungeons` | Dungeons & Raids window | `Modules/Journal/DungeonWindow.lua` |
| `Widgets`, `WidgetStates` | Top bar, experience bar, blessing bar, flight timer | `Modules/UI/TopBar.lua`, `Modules/Progress/Bars.lua`, `Modules/Class/Paladin.lua`, `Modules/Map/Flights.lua` |

## Settle this first

The owner plays with EllesmereUI on. Today `W.EUI()` hands our window's font, buttons and colors to EllesmereUI's skin, so most of this look would not show for them. Ask the owner once, before Step 1:

- **Our own look always (recommended):** the window and widgets use this design. EllesmereUI's skin becomes a choice on the Look page.
- **Follow EllesmereUI:** only the layout changes show while it's on; the colors and fonts show without it.

## The look

The slate greys come from the logo. The accent is the class color of the character being played.

| Use | Hex |
|---|---|
| Sidebar rail, wells (search, bar tracks) | `#101419` |
| Window | `#171b21` |
| Cards | `#1f252d` |
| Raised: buttons, chosen row, switch when off | `#2b333d` |
| Lines | `#343e49` |
| Text / second text / faint text | `#efe9dc` / `#b4b8ba` / `#939ba3` |
| Accent | the class color (the mockups show a paladin, `#f48cba`) |
| Text on the accent | near-black `#14110f`, or white where that reads better (shaman) |
| Experience, and "running out" | gold `#e3b55c` |
| Missing (marks / text) | `#e2574c` / `#f28b80` |
| Good | `#86d391` |
| Rare item names on dark | `#7ab6ff` |

Rules:

- The accent is for what is on, chosen or pinned, and for the one main button. Not for headings or ordinary icons.
- Cards stand out by shade, not by a border around everything.
- A small diamond marks the chosen section (`Media/Diamond.tga` may serve).
- No text shadow inside windows. Widgets drawn over the world may keep one.
- Add this as a new theme in `Core/Themes.lua` and make it the default. Keep the existing themes working: take colors from the theme and `W.Accent()`, never fixed in a page. Someone who picked a theme keeps it.
- Rounded corners need textures (nine-slice or masks). Get the layout right with square corners first.

### Accent from the class color

The owner asked for every accent to follow the class color, except the experience bar. `mockups/Classes.png` shows all nine classes.

- Do it in one place, `W.Accent()`: a color the player picked on the Look page first, else the class color from `RAID_CLASS_COLORS`. On the Look page, "Your class's" becomes the default choice, with "The theme's" and "Any color" still there. Settings are shared by all characters, so save the choice and not the color.
- Accents used as text go through `W.AccentForText()`, which already brightens dark ones (shaman). Pick the text on an accent button by how light the accent is.
- The experience bar and the experience line on the top bar are always gold by default. Today `xpBar` has `theme = true`, which would turn it into the class color, so change that default the way `CLAUDE.md` describes (`was`, and a higher `version`). Its default color for finished quests is nearly the same gold: give that one another color so the two can be told apart.
- States keep their own colors whatever the class: good, running out, missing, item quality. For a hunter, rogue, druid or shaman the accent comes close to one of these, so a state always has a sign besides its color (a count, a word, a strip, a plus or minus).

Fonts (in `fonts/`, both under the Open Font License, so keep the license files beside them in `Media/`): Marcellus for window titles and pinned cards; Fira Sans Regular, Medium and SemiBold for the rest. Nothing under 13 px in the mockups. Offer them in `W.Fonts()`. Keep the player's own font choice, and fall back to the game's font where a language's letters are missing (Cyrillic, Korean, Chinese).

## Steps

One pull request for each. Stop after each so the owner can try it in the game.

**1. Theme and window frame.** The new theme, the class color accent (with the experience bar kept gold) and the fonts. The sidebar becomes a rail of six sections (Home, Character, Combat, World, Bags & Gold, Interface) with Setup at the bottom (Modules, Look, Layout, Profiles). A second column lists the chosen section's pages with how many features are on; Home has none. Modules that are off still need a way in, and so does the "Other" group if anything lands there. Search moves to the header; Reload UI becomes an icon with a tooltip, and must still stand out when a reload is needed.

**2. Home.** Character strip (level, experience, gold, bag space, durability), pinned cards with art, the windows of `H.WINDOWS` in four groups by topic, then the class's switches. Pinning must still work from the list, on hover for example.

**3. Settings pages.** Options in named groups (for Threat: Show It In, Rows, Threat, Color, Size) in place of one long grid. Where a feature shows becomes a row of chips. Sizes get a slider that still allows an exact number. Descriptions wrap in full. Keep every option that exists today, even if a mockup leaves it out.

**4. Live preview.** Beside the options, drawn by the feature's own code with sample data and updated at once. This is new work: start with the threat meter, then others one at a time. Hide it when the window is narrow.

**5. Modules page.** Rows with one-line descriptions, "2 of 4 on", and the feature switches when opened.

**6. Dungeons & Raids.** One loot table sorted by For You, upgrades first and tinted. Choosing a boss on the left filters it. Boss is a column, not a heading. Losses are quiet grey, not red.

**7. Widgets.**
- Top bar and experience bar join into one piece when both are on and at the same edge; the numbers show on hover. The experience bar still works alone. Keep rested and quest experience, every existing piece, and the background opacity option.
- Blessing bar: a strip under each icon for time left; missing is greyed with a count; hidden shows "?". The "who gives what" button joins the tray. The buttons are secure: size, place and attributes change only out of combat.
- Flight timer: the next stop is a mark on the line, with "Land there" beside it. Keep the "~" for guessed times.
- Positions players saved must not move.

## Every step

- Fits at the smallest window, 860 by 560, and at the default, 1080 by 720. The mockups are 1300 by 880.
- No feature, option, saved key or slash command goes missing.
- Run `python3 tools/tests/run.py`, then draw the changed screens with `tools/preview.py` and compare them with the mockups.
- List what to try in the game.
- **Don't merge until the owner has tried it in the game**, even though `CLAUDE.md` allows merging.

## About the mockups

Numbers, names in the threat meter and blessing times are samples. `mockups/img/` was cropped from screenshots for the drawings only: in the addon use the game's own icons and the art file IDs already in `Core/Home.lua`. Don't commit that folder. If the rest of this folder goes into the repository, give it an `export-ignore` line in `.gitattributes`.
