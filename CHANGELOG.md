# Changelog

## Unreleased
- Fix: a click with Shift, Ctrl or Alt held on a party or raid frame (or any other) selected nothing: the game drops a "target" click with a modifier that has no click binding of its own. These clicks now target the unit too; click casting bindings (Clique, the game's own) still win. Thanks to **user_fxuf2xfsws5djusu**!
- Ready check on the unit frames, as in Luna: waiting / ready / not ready, kept a few seconds after the check (Indicators → Ready check, on by default). Thanks to **DrGrog**!
- Auras inside the frame, as in old Luna's raid frames: new position "Inside the frame (bottom)" for buffs and debuffs (Auras tab). Thanks to **user_fxuf2xfsws5djusu**!

## 0.17.12
- Aura timers as in Luna: the time left is yellow and turns red in the last 5 seconds (Auras tab → "Colour the time left", on by default). Times and stack counts now sit above the cooldown swipe, so they keep their full brightness. Thanks to **karrier_user_slouyac50poxg707**!
- Auras on raid frames: the Raid page has an Auras tab now (off by default; small icons when turned on). Thanks to **Nimbly_Bimbly**!
- Temporary weapon enchants (poisons, sharpening stones, oils) show in front of the player's buffs, as in Luna (Player → Auras → "Weapon enchants", on by default). Thanks to **Twiz777**!
- Rested experience on the experience bar, as in Luna: new tag [rested] ("(+4.2K)"); the default experience text is now "[xp][rested] [percxp]" (also in existing profiles that still had the old default). Thanks to **carnage0975**!
- Dead players and ghosts: their health and power bars are now empty and grey (the game still reported some health and mana for them). Thanks to **karrier_user_slouyac50poxg707**!
- Fix: 3D portraits could switch to the 2D stand-in although the model had loaded (character models have no file of their own, and right after login loading takes longer). The 2D portrait now only stands in when no model loaded at all. Thanks to **carnage0975**!

## 0.17.11
- Border on elite and rare units: Borders tab of each frame → "On elite / rare" (off by default). Elite, rare elite and bosses get a yellow edge, rares a silver one; aggro and mouseover show over it. Thanks to **maTzeprei**!
- Option to hide the frame names in config mode (Player, Grp 1, Party Targets 1 ...): General → "Frame names in config mode". Thanks to **maTzeprei**!

## 0.17.10
- Fix: warriors' enemy targets could fade in melee range again. A range spell only counted when its rank 1 was known, but once a higher rank replaces it (Heroic Strike around level 30) rank 1 can count as unknown, so no melee spell was left. Spells are now asked by name (with the rank you have), and more melee spells count (Rend, Hamstring, Sunder Armor ...; hunters: Wing Clip, Mongoose Bite). Thanks to **karrier_user_slouyac50poxg707**!

## 0.17.9
- Fix: [levelcolor] showed some mobs grey that still give experience (e.g. 6 levels below you). It now takes the game's own difficulty for the unit, as Blizzard's target frame does. Thanks to **carnage0975**!
- The PvP flag (faction crest, FFA icon) is now shown by default on the player, target, focus and party frames, also in existing profiles (once). Turn it off per frame under Indicators → Player vs. Player.

## 0.17.8
- Fix: in combat, friendly targets (and Target of Target) faded even in melee range: the game answers the 28 yards check with "too far" for everyone in combat. In combat it is no longer asked; friends in your group fade by the group range (about 40 yards), other friends stay visible. Thanks to **karrier_user_slouyac50poxg707**!
- Fix: warriors' enemy targets did not fade in combat when Charge could not be checked (outside Battle Stance). Intercept (8-25 yards) now counts as well: every known range spell is asked until one answers. Thanks to **karrier_user_slouyac50poxg707**!
- Option to show numbers without the thousands separator (1234 instead of 1,234): General → "Thousands separator in numbers". Thanks to **karrier_user_slouyac50poxg707**!

## 0.17.7
- Your own font file: General → "Custom font file". Put the font into a folder of its own under Interface\AddOns (e.g. Interface\AddOns\LUF_Fonts\Myriad.ttf), restart the game and enter the path; it shows up as "Custom file" in the font list. For fonts that cannot ship with an addon (like Myriad). Thanks to **DrGrog**!
- Font outline: None, Thin or Thick (was on/off; "on" stays Thin). Thanks to **DrGrog**!

## 0.17.6
- Fix: 3D portraits that get no model at all, even in view (e.g. NPCs in dungeons), stayed a black box. The 2D portrait now stands in on the same spot until a model loads. Thanks to **carnage0975**!
- Width limit per text, as in Luna: Tags tab of each frame → "Left/Center/Right width limit (% of bar)". A longer text (e.g. a long mob name) wraps onto a second line instead of running into the health on the right; 50 = half the bar, 0 = off. Thanks to **DrGrog**!
- New tags [perhpnum] and [perppnum]: health and power in percent without the % sign. Thanks to **DrGrog**!
- Fix: [shortname:x] cut names by bytes, so a name could end in half an umlaut or accent. It now counts letters. Thanks to **DrGrog**!

## 0.17.5
- Fix: 3D portraits showed an empty black box for units out of sight range or offline (and could stay empty on polled frames like Target of Target). They now show Blizzard's question mark model until the unit comes into view, then its model; the frames check this once a second. Thanks to **carnage0975**!
- Range fading for warriors (and hunters): an enemy between melee and Charge's minimum range (about 5-8 yards) no longer fades. Out of combat the trade distance tells; in combat the frame remembers that the enemy was in melee last. Only when you close in from Charge range during combat can it fade for a moment until you reach melee. Thanks to **karrier_user_slouyac50poxg707**!
- GitHub releases now carry a release.json next to the zip (flavours forever and mainline), so WowUp offers the addon for WoW: Forever too, not only for Retail. Thanks to **Lykias1**!

## 0.17.4
- Retail patch 12.1.5 (and the 12.1.7 PTR): the addon is no longer listed as "Out of date".
- GitHub releases are now tagged with their version (v0.17.4, ...) instead of one "latest" tag, so addon managers like WowUp see new versions, and older releases stay available. Thanks to **Lykias1** for the suggestion!
- Range fading of target frames for warriors: enemies now count as in range within Charge range (8-25 yards) or melee, also in combat (before: 28 yards, and only out of combat). Hunters likewise use Auto Shot or melee. Only the few yards between melee and the minimum range fade, where neither can be used. Thanks to **user_slouyac50poxg707**!

## 0.17.3
- Fix: debuffs "With the buffs (own row)" could join the buff row when "Bigger debuffs" was on (your own debuffs opened the row, but debuffs on you come from enemies). All debuffs now start on a row of their own. Thanks to **user_slouyac50poxg707**!
- Fix: debuffs set to the same position as the buffs (e.g. both "Above the frame") ignored their X/Y offsets. They now get a place of their own right after the buffs, with their own side, limit and offsets (Y counts from the buffs). Thanks to **user_slouyac50poxg707**!
- Fix: range fading of target frames for classes without a fitting spell (warriors, rogues, hunters): friendly targets were always faded, enemies already at about 8 yards (Throw and Charge have a minimum range). These classes now use the follow distance (about 28 yards); spells with a minimum range are no longer used. New option on the Range tab of target frames, "Measure with": your spell, else 28 yards (default) / 28 yards / your spell only. In combat the game answers the 28 yards only for friends, so enemies then stay visible. Thanks to **user_slouyac50poxg707**!

## 0.17.2
- Fix: the debuff border and highlight in "Your own" mode (debuffs you can dispel) lit up on enemies too, e.g. a poison on an enemy target for a paladin. They now only show on units you can help. Thanks to **carnage0975**!
- Fix: on the Filters page, a list name typed and "Create" clicked right away (without Enter) was not taken, so no list was made and nothing could be added. Names (filter lists, rename, import, new profile) are now taken while typing, and the aura search starts by itself after a short pause. "Add aura" now sits right below the list settings, above the auras in the list, so it is seen without scrolling. Thanks to **user_slouyac50poxg707** for the report!
- Range fading for targets: Target, Target of Target, Focus, Focus Target, Party Targets and Raid Targets now fade out of range too, measured with one of your spells (about 30-40 yards; a heal or buff on friends, an attack spell on enemies). Classes without such a spell keep these frames opaque. Thanks to **user_slouyac50poxg707** for the idea!

## 0.17.1
- The elite dragon on the target frame is off by default now (also turned off once in existing profiles): the level text already shows + / R / B. Turn it back on under Target → Indicators → Elite. Thanks to **Abula3**!
- Config mode (/luf unlock) shows placeholder buffs and debuffs up to the max. counts you set, laid out like the real rows (size, position, grow side, limit, offsets), so you can place everything around them. The real auras come back when you lock the frames. Thanks to **claviculastooge**!

## 0.17.0
- Raid targets (new page "Raid Targets", off by default): the target of every raid member as a small frame right of the member's raid frame, with the raid mark (skull, cross ...) on it. The raid groups make room for them on their own; "Space between groups" now goes up to 200. Thanks to **maTzeprei** for the idea!

## 0.16.1
- Combo points on the target frame show only while you have combo points there, as in Luna (Target → Combo points → "Only while you have combo points", on by default). Thanks to **carnage0975**!
- Grow direction for Main Tank and Main Assist frames, as in Luna: down, up, right or left (Main Tank / Main Assist → General). Sideways leaves room for their target frames. Thanks to **claviculastooge**!

## 0.16.0
- Right-click your own buffs on the player frame to cancel them, also in combat (as on Blizzard's buff frame). Player → Auras → "Right-click a buff to cancel it" (on by default). Thanks to **claviculastooge** for the idea!
- Hide Blizzard's buff and debuff icons at the top right: Hide Blizzard page → "Buffs and debuffs" (off by default; show them on the player frame instead via Player → Auras). Thanks to **claviculastooge**!

## 0.15.3
- Pet cast bar: the pet frame gets a cast bar (Fire Bolt, Seduction ...), on by default, slim below the frame; Pet → Cast bar for size and position. Thanks to **vbrokop** for the idea!

## 0.15.2
- Fix: Target of Target (and other "target of ..." frames) showed a player in green instead of the class colour when your target was an NPC. The game keeps the class secret for such chains; the class colour now comes from the game's own colour then (Blizzard's class colours), for the health bar and `[classcolor]`. Thanks to **carnage0975** for the report!

## 0.15.1
- Click casting: every frame is registered for Clique (and other click-cast addons that use the shared ClickCastFrames list), so your Clique bindings work on our frames. Thanks to **DDsareX** for the idea!
- Fix: `[br]` showed only the first line. Texts with a line break now allow more lines (single-line texts stay unwrapped as before).

## 0.15.0
- Combo points on the target frame (WoW: Forever), as in Luna for vanilla: they belong to the target there, so the row now sits on the target frame (Target → Combo points: position, height, spacing). Player → Class power → "Combo points on the target frame" (on by default) moves them back to the player frame. Retail keeps them on the player. Thanks to **carnage0975** for the idea!
- `[br]` tag: a line break in any text, as in Luna, e.g. `[nameafk][br][perhp]` on the raid frames. Thanks to **spudster90**!
- Raid pets, as in Luna (new page "Raid Pets", off by default): the pets in the raid as small frames, packed into columns without gaps (re-sorted out of combat), with squares, borders, highlight and range fading like the raid frames. Pets per column and spacing adjustable. Thanks to **spudster90** for the idea!
- New tags for WoW: Forever surnames: `[fullname]` (name and surname, e.g. "Lizzarick Shamtest") and `[surname]`. Put them in any text on the Tags tab, e.g. `[fullname]` instead of `[name]`.

## 0.14.1
- Totem timers: the time left now shows as a number on each totem bar (over a minute as m:ss). Player → Class power → "Shamans: time left on the totem bars" (on by default).
- Fix: `[smarthealth]` (and the other smart health tags) showed nothing on dead, ghost and offline units instead of "Dead" / "Ghost" / "Offline". Found with the new `/luf debug`.
- The options window (and the debug window) can be closed with the X in combat too: the button hides the window itself instead of going through Blizzard's panel manager, which is locked in combat.
- `/luf debug`: errors the addon catches (in event handlers, tags, timers) are collected instead of getting lost; the first one prints a hint in the chat. `/luf debug` opens a report to copy (version, game, every error with how often it happened), handy for bug reports. `/luf debug clear` empties the list.
- Faster: the fast power update (smooth energy/mana) now redraws only texts with power tags ([pp], [mana] ...) instead of every text on the frame; power events do the same. The chosen font is looked up once instead of for every text.

## 0.14.0
- Totem timers, as in Luna: for shamans the class power row (Player → Class power) shows four bars for fire, earth, water and air that run down while the totem stands. Works in combat. Thanks to **Twiz777** for the idea!
- Druid mana bar, as in Luna: in bear and cat form your mana shows as an extra bar below the power bar (Player → Power bar → "Druid mana bar"; height, position, own texts on the Tags tab). Comes and goes with the form, also in combat. New tags `[mana]` and `[maxmana]`. Thanks to **spudster90** for the idea!
- Show yourself in the party frames, as in Luna: Party → General → "Show yourself in the party (on top)". You take the first place, party 1-4 follow below. Off by default. Thanks to **spudster90** for the idea!
- Fix: the elite/rare dragon did not show any more since 0.13.0. It shows again, and "Mirror" turns it around reliably. In config mode (/luf unlock) the dragon is shown on the frame, so it can be placed without an elite target.

## 0.13.2
- Incoming heal colours on the Colors page: your own heals, heals from others and absorb shields, each with a colour picker (e.g. for red/green colour blindness). Thanks to **snmartino** for the idea!

## 0.13.1
- Fonts: a text could stay empty with a font that was not loaded yet (e.g. from another addon) until the outline was toggled. Fonts are now loaded at login and set once more shortly after login and after every font change.
- Bar order, as in Luna: every bar tab (health, power, empty, experience) has "Position (1 = top)", e.g. the empty bar above the health and power bars. Thanks to **fmjrrmg** for the idea!

## 0.13.0
- Fonts, as in Luna: General → "Font" offers the game's fonts (Friz Quadrata, Arial Narrow, Skurri, Morpheus), seven free fonts that ship with the addon (Aldrich, Bangers, Faster One, Iceland, Inconsolata, Trade Winds, Vera Serif) and every font another addon registered with LibSharedMedia. "Font outline" adds an outline to the frame texts. Thanks to **LagaerthaTV** for the idea!
- Tag offsets are back: every text (left, center, right) on every bar has an X and Y offset on the Tags tab. Thanks to **lovemefaster**!
- Elite/rare dragon: "Mirror" turns it around, plus an X/Y position. Thanks to **lovemefaster**!

## 0.12.0
- Class power on the player frame (new "Class power" tab): combo points (rogue, druid in cat form; in Forever on your target, as Classic does it), and in Retail holy power, soul shards, chi (Windwalker), arcane charges (Arcane) and essence, as a row of points above or below the frame. Works in combat: every point fills itself from the game's value. Height and spacing adjustable. (Death Knight runes are not included yet.) Blizzard's own class bar (holy power, combo points, soul shards, chi, arcane charges, essence) is hidden meanwhile; untick "Hide Blizzard class bar" to keep it. The row sits directly on the frame; a cast bar (and auras) on the same side move further out to make room.
- Your own power (energy, mana, rage ...) and your pet's now run up smoothly point by point, as on Blizzard's frames, instead of jumping every few seconds.
- Five second rule (Forever): after you spend mana, a spark runs along your mana bar for 5 seconds, the time until your mana regenerates again. Player → Power bar → "Five second rule" (on by default).

## 0.11.0
- **Retail (Midnight 12.x) support:** the same addon now also loads in Retail WoW (one download for both games, the client picks the right interface version). Retail classes (Death Knight, Demon Hunter, Monk, Evoker) and power types (runic power, astral power, maelstrom, insanity, fury, pain, others from Blizzard's colours) are included; Classic-only options (pet happiness and loyalty, pet XP, master looter) are hidden in Retail.

## 0.10.3
- Buffs and debuffs at separate places: Auras tab → "Debuff position". "With the buffs" keeps them together as before; Below / Above / Right / Left gives the debuffs a place of their own, e.g. buffs above the frame and debuffs below. Thanks to **vbrokop** for the idea!
- Horizontal limit side and horizontal limit, as in Luna, separately for buffs and debuffs: above/below the frame the icons start at the left edge (growing right) or at the right edge (growing left), and a row may be 20-150 % of the frame width.
- Bigger buffs / bigger debuffs, as in Luna: your own auras are shown larger (+0-20 px), the others follow at the normal size. Works in combat; the max. count applies to your own and to the others' auras each.
- X and Y offset for buffs and for debuffs: move each block left/right and up/down (-100 to 100 px), e.g. buffs a little higher above the frame.
- Time left position: below the icon (as before), in the icon or above it.
- The Auras tab is laid out like Luna's: everything for buffs, then everything for debuffs.

## 0.10.2
- Raid frames in a party, as in Luna: Raid → General → "Use the raid frames in a party too". In a party the first raid group shows you and party 1-4 (with everything set up for the raid: squares, borders, range ...); in a raid the frames switch back. "Hide the party frames then" (on by default) hides the party frames meanwhile. Off by default.

## 0.10.1
- The chat command is now `/luf` (e.g. `/luf unlock`). The old `/lzuf` and `/lizuf` still work.

## 0.10.0
**Heads-up for existing users:** this update turns on a few new things by default on every
frame: a white border on mouseover, a debuff border for debuffs you can dispel, and the raid
target, leader, master looter, resurrection and role icons, and combat text on player, pet and
target. Switch them off per frame on the Borders, Indicators and Combat text tabs.

- Options window reorganised with tabs, as in Luna: every unit page now has tabs for General, Health bar, Power bar, Cast bar, XP bar, Portrait, Incoming heals, Auras, Range, Indicators and Tags (only the ones that apply to that frame). The selected tab is kept when you switch between frames.
- Squares, as in Luna: nine indicator squares per frame (corners, edges, centre) on player, pet, target, party, party pets and raid. Types: aggro, aggro (target's target), buff, my buff, debuff, my debuff (each from a spell list), dispellable debuff (coloured by type) and missing buff. Shown as a coloured square or with the spell icon, optional cooldown swipe, size and offset per square. Works in combat through the game's aura system; spells are matched by ID (names of spells from your spellbook are converted automatically).
- Filters page, as in Luna: named filter lists shared by all characters. Create, rename, delete, export and import lists; search auras by name or spell ID (the rank is shown after the name, e.g. "Demon Armor  Rank 1  ID: 706") and add them with one click; hover a result for its tooltip. Each frame's Auras tab can use a list to hide those buffs/debuffs or to show only them, and every square can take its spells from a list.
- Borders, as in Luna (new Borders tab on every frame): a coloured edge on mouseover (white), on aggro (threat colour) and on debuff (Off / Your own = ones you can dispel / All), coloured by type: magic blue, curse purple, poison green, disease brown, others red. The debuff border works in combat and wins over aggro and mouseover. Size 1-10 and "Always on top".
- Indicators, as in Luna (Indicators tab on every frame): raid target icon, class, master looter, leader, PvP flag and incoming resurrection, each with on/off, size, point and X/Y offset; plus the elite/rare/boss dragon on the left or right side of the frame (on for the target).
- Role indicator: tank, healer or damage icon of group members (as set in the group menu).
- Raid assistant indicator: the assistant icon on raid assistants (where the leader's crown sits).
- Main tank and main assist indicators: Blizzard's shield and sword icons on members with that raid role.
- Highlight, as in Luna (new Highlight tab): the frame lights up on mouseover, when it shows your target, and/or tinted by debuff type (ones you can dispel, or all; works in combat). Strength adjustable. Off by default.
- Colors page, as in Luna: class, power, reaction, pet happiness, static health, cast bar, channel, tapped and offline colours, each with a colour picker; per profile, with a reset.
- Combat text, as in Luna (new tab): damage (red), heals (green), energize (blue) and misses, dodges, parries ... flash on the portrait and fade out; critical hits are larger. On for player, pet and target, font size adjustable.
- Empty bar, as in Luna (new tab): a bar without a value, only for texts, with its own weight, background colour and tags. Off by default.
- Focus frame (with cast bar and debuffs) and Focus Target frame (off by default); Blizzard's focus frame is hidden like the other Blizzard frames.
- Main Tank and Main Assist frames, as in Luna, each with a target frame next to it: up to four main tanks and two main assists, taken from the raid roles (set by the raid leader); they follow role changes out of combat. Placed and styled like every other frame.
- Party Targets, as in Luna: the target of each party member, next to the member's frame (upper half; the party pet sits below). Off by default: Party Targets → General → Enabled.
- Hide Blizzard page, as in Luna: every "Hide Blizzard frame" setting (and the cast bar) in one place.
- Indicator icons go up to 80 px; in config mode the raid target icon shows one mark (skull) instead of the whole sheet.
- Squares: the list types are now called "(from filter)", and two new types need no list: "My buffs (any)" (any buff you cast) and "Castable buffs" (any buff you are able to cast).
- Squares can show several auras: "Number of icons" (1-8) and the direction further icons grow (right, left, down, up), for every aura type except "missing".
- Config mode: stand-in party/raid frames now show your own auras in their squares, aura rows and debuff border, so you can see how they will look. Aura squares show no placeholder there any more (only aggro squares keep their coloured preview).
- Hovering a frame shows the unit's tooltip.
- Download zip now carries the version in its name (LizzaricksUnitFrames-0.10.0.zip); the folder inside stays LizzaricksUnitFrames.
- Every slider now has an input box: type the value and press Enter (kept within the slider's range; "0,35" and "0.35" both work).

## 0.9.2
- New tag `[statuscolor]`: starts red while in combat and green while resting (player only). Combat wins over resting. Example: `[statuscolor][name][nocolor] [smarthealth]`.

## 0.9.1
- New tag `[resting]`: shows "(Resting)" in an inn or a capital city (player only). Player texts update as soon as you enter or leave a rest area.

## 0.9.0
- Status icon on the player frame, as in Luna: crossed swords in combat, an animated "Zzz" while resting. Uses Blizzard's own player frame art.
- Options → Player → Status icon: on/off, size and position (9 anchor points). On by default, bottom left, 16 px.

## 0.8.1
- Unticking a "Hide Blizzard …" option (frames or cast bar) now offers to reload the interface: a hidden Blizzard frame can only come back after a reload.
