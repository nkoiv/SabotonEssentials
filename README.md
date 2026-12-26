# Saboton Essentials

A modular World of Warcraft Forever addon with consumable reminders, dungeon-exit assistance, party cooldown tracking, combat alerts, gathering and mob timers, chat-tab visibility, tank-target nameplate marks, Spy enhancements, and creature links. Configure it through Options or `/saboton` commands.

## Getting started

1. Follow [Installation](#installation), then open `/saboton options` or use the minimap button.
2. Read [Modules](#modules) for feature defaults and limitations. Party Cooldowns display is off by default, but cooldown sharing is on.
3. Use [Commands](#commands) for the slash-command reference and [Configuration](#configuration) for saved-settings limitations.

For contributors: [module authoring instructions](.github/instructions/new-module.instructions.md), [technical notes](#technical-notes), [tests](#tests), [live-testing checklist](docs/LIVE_TESTING.md), [settings lifecycle](docs/SETTINGS_LIFECYCLE.md), and [releases](#releases).

## AI disclaimer

Generative AI was heavily utilized in creation of this mod and the modules below.

## Modules

### AutoGhetto (`autoghetto`) - experimental

AutoGhetto helps a player alone in a dungeon leave via the game's group-removal
behavior. In Options, **Offer to help with dungeon exits** is off by default.
The options page explains that an opted-in helper answers requests while solo,
and outside dungeons; other instance types and combat are allowed. The helper
invites the requester, who automatically accepts only a matching invite; the
client may still block the invite or acceptance.

The dungeon player must also be solo and out of combat. A small hearthstone
button appears while alone in a dungeon, initially three-quarters across the
screen. Drag its **GHETTO** header to move it; its position is saved. Click
the icon to search, or click it again to cancel. The button also shows search
and timeout status. Alternatively, use **Find a helper** in AutoGhetto Options
or `/saboton autoghetto go` (`/saboton options autoghetto` opens its options).
The addon searches a bounded
sample of the player Who list and sends hidden addon whispers; only available,
opted-in SabotonEssentials players respond. It probes up to eight candidates
immediately, then paces further whispers and retries throttled probes or
reservations. Who response time and client throttling can still delay discovery.
Once the chosen helper invites the requester, the addon verifies the two-person
group and that the helper is its leader before requesting to leave. No promotion
is needed. The requester's accepted invitation popup is dismissed after the
matching group is observed. Both players need this version of the addon; older
AutoGhetto versions use an incompatible handshake. The game controls the actual relocation.

**Use guild members only** is on by default in the requester's AutoGhetto
Options, searching their guild across all levels. It does not change who the
player offers to help. The requester must be in a guild; only Who results with
a readable matching guild are contacted. Turn it off to search more broadly.
Helpers still need to opt in and be solo.

This is experimental: the helper-invites flow still needs in-game verification.
An earlier background Who search timed out for an unknown reason.
Who results are limited, replace the current Who list and may be affected by
another addon or your own search. Close Who and Friends windows before starting.
The addon temporarily routes Who results to the UI and suppresses hidden Who
window updates; those windows are restored after the result or timeout. A
search can miss available helpers; repeated searches use
different level ranges when guild-only mode is off. Guild-only searches can
still miss helpers if the guild's results exceed the client or addon limit.
For troubleshooting, use `/saboton autoghetto debug on` on each client and
`/saboton autoghetto debug off` to stop. Debugging resets on reload and prints
the Who query, results and helper handshake to chat, including player and guild
names; review them before sharing. A Who update can belong to another search.
Client restrictions, chat throttling, name formats,
faction/realm boundaries, invite or leadership rules, and combat may prevent
the handoff. A Who request times out after 10 seconds, and a search is limited
to 75 seconds overall; a completed sample waits up to eight seconds for responses.
If it stops, check your group and any pending invite. Cancel does
not revoke an invite already sent. The helper opt-in is account-wide and subject
to the SavedVariables limitation in [Configuration](#configuration).

### Party Cooldowns (`partycooldowns`) - beta

An optional window tracks group cooldowns and active effects. Display is **off by default**, while background sharing is **on by default**; these settings are independent. Toggle the display with `/saboton partycooldowns enable` or `disable`, and sharing with `/saboton partycooldowns sync on` or `off`.

Set **Row height** in Options to 16-40 pixels (default 20); smaller rows show active effects and cooldowns on one line.

Reports are limited by what the Forever client and group members expose. **Unknown is not ready**, and Soulstone application does not indicate resurrection availability. Preview rows are simulated and are never transmitted.

See the [Party Cooldowns guide](docs/PARTY_COOLDOWNS.md) for abilities, status meanings, movement, commands, sync, persistence and beta testing.

### Consumables (`consumables`) - experimental

Open **Manage consumables...** near the top of Consumables Options to select individual items; none are selected by default and there are no class presets. Use **Add** in the manager to create more bars, then browse them with the arrow buttons. Each bar has an independent tracked-item selection, lock and position; existing settings and position remain on bar 1. To move a bar, select it with the arrows and uncheck **Lock selected bar**, then close the manager and drag its handle or any of its icons out of combat. Alt-drag an icon to move its bar while locked. Check the lock again after moving an unlocked bar. If a bar is off-screen, select it and use **Reset position** outside combat. Unpositioned extra bars start offset from bar 1. Select an extra bar and choose **Remove**, then confirm, to delete that bar and its selections; bar 1 cannot be removed and removal is unavailable in combat.

Search names, filter by category, or switch between All, Tracked and In bags. Active filters are shown in brackets; **Clear filters** resets the search and both filters. Items in your bags are highlighted and listed first; unreadable counts appear as `?`. Click a row to track or untrack it, and hover for item details and caveats. Weapon reminders display and search by their chosen application item. Visibility and behavior settings are shared by all consumable bars. All consumable bars are enabled by default and appear in a party or raid; choose **Always** or **Raid only** instead. The location selector defaults to **Always**; choose **Only in instances** to require both the chosen group condition and an instance. Battlegrounds and arenas count as instances, but **Hide in battlegrounds** is enabled by default and also hides unlocked drag handles. Unlocking temporarily bypasses the group and location filters. Each bar orders flasks, elixirs, other items, weapons, food, drinks, potions and recovery items from left to right, wrapping after 12 icons; protection potions remain on a separate row.

**Always show in capital cities** is off by default. When enabled, it bypasses group and instance filters in capital cities, Everlook, Gadgetzan and Powerfuse Port; the bar must still be enabled and battleground hiding takes precedence. Capital cities use the client's city-map API, while the two established goblin towns use localized area names. Powerfuse Port currently matches its English subzone name; its exact name and behavior on non-English clients require in-game verification.

The separate **Poisons** bar is enabled by default for rogues and disabled for other classes; no poisons are selected initially. Use **Manage poisons...** to select an automatic family: Instant, Deadly, Crippling, Mind-numbing or Wound. Open the Poisons profession window to discover the highest learned rank; until then the automatic icon shows `?` and cannot apply an item. The last discovered rank is saved per character and refreshed when the profession data updates. After learning another rank, open the profession again to refresh it. The selected rank is used even if only lower ranks are in your bags.

Check **Show all ranks** in the manager to select specific ranks manually. Automatic families and individual ranks are independent selections, so tracking both shows both icons; hiding rank rows does not remove selections. Earlier individual-rank selections are retained. Unlock the separate handle to move the bar. It remains visible independently of the consumables bar's group, instance and battleground filters. Its icons show the chosen rank's bag count, not whether a particular poison is on either weapon. Click an icon, then select a weapon to apply it. Rank and layout changes made in combat apply after combat.

The catalogue uses the Forever [poison trainer](https://www.wowhead.com/forever/npc=6707/fahrad#teaches-recipe), [Instant Poison recipe](https://www.wowhead.com/forever/spell=8681/instant-poison), and [Handbook of Deadly Poison V](https://www.wowhead.com/forever/item=21302/handbook-of-deadly-poison-v). Sebacious, Numbing, Atrophic and Occult poisons are omitted: their presence in Wowhead's item database does not establish that their recipes are obtainable in Forever.

To craft, open your Poisons profession window, shift-click a poison icon, enter a quantity and click **Craft**. The recipe must be learned, the crafting window ready and enough reagents available. The game performs the batch; repeated shift-clicks do not add to a queue, and the addon does not track craft progress. Automatic rank discovery, crafting and recipe availability depend on the client and need in-game verification. The [crafting API](https://warcraft.wiki.gg/wiki/API_C_TradeSkillUI.CraftRecipe) accepts a repeat count and requires a hardware event, so the final Craft button initiates the batch.

Each selected item gets its own icon. Green and a dimmed icon mean its tracked buff is active; yellow means missing, red means missing with none in bags, and blue or `?` means the buff is unknown. The center shows readable remaining time and the corner shows the bag count (`?` if unavailable). Left-click an icon to use its item, even if the buff is already active. By default flasks require two clicks: the first shows **Confirm**, and the second uses the item. Moving the pointer away or hiding the bar cancels confirmation. In Options, set **Confirmation click** to Never, For flasks, or For all consumables (including weapon items). The game controls usability, cooldowns and whether the use succeeds; the addon never uses items automatically.

Items with a known bag count of zero remain visible by default with a gray icon; an active buff still shows green and its timer. Enable **Hide unavailable items** to hide an icon only when its buff is missing and its item is out of stock, or a recovery item is out of stock. Active or unknown buffs and unreadable item counts remain visible. Hidden selections return when the buff becomes active or the item is back in bags. This also applies to weapon reminders and their chosen application items.

Main-hand and off-hand are optional separate reminders. Choose the oil or stone for each in Options; click the hand icon and then select the weapon if the game prompts for a target. These reminders detect **any** temporary enchant or imbue on that hand, not whether it is the chosen oil or stone.

The catalogue includes Forever elixirs, flasks, food and timed-buff potions alongside common older consumables, drawing on the [Method Forever guide](https://www.method.gg/wow-forever/list-of-all-consumables-and-enchants-in-wow-forever) and Forever item and spell data. The **Potions** category includes [Potion of Demon Slaying](https://www.wowhead.com/forever/item=9224) and [Potion of Beast Slaying](https://www.wowhead.com/forever/item=250955). The **Drinks** category includes Rumsey Rum varieties and Gordok Green Grog; each tracks its own buff, not an alternative drink's buff. **Recovery** contains Major Mana Potion, Major Healing Potion, Major Healthstone and Thistle Tea. Recovery icons track bag counts, not buffs or cooldowns: white means available, red out of stock, and blue unknown. Healthstone counts include improved variants; the available variant is selected outside combat, so a change during combat takes effect afterward. Damage items and permanent enchants are outside this reminder. Some foods and Firewater items share an effect ID, sometimes across different strengths: all selected items sharing that ID show active, and the addon cannot identify the item or strength used. Manager tooltips flag these cases. Item/effect IDs and click behavior still need in-game verification on Forever.

Changes to bar visibility, including entering or leaving an instance, selection, layout, confirmation mode or weapon items made in combat are applied after combat; the prior buttons and their actions remain in place until then. Showing or hiding icons based on stock or buff changes also waits until combat ends. If battleground status is unavailable, the addon warns and uses normal visibility; if instance status is unavailable, the instance-only filter warns and hides locked bars. Restricted or unavailable aura data is shown as unknown, not as missing. Consumables settings, tracked selections and all bar positions are per character. Each character initially inherits any older account-wide consumables settings, then saves changes independently. The module enable switch remains account-wide. Settings are subject to the SavedVariables limitation in [Configuration](#configuration).

### Squeaky Toy (`squeak`)

When a player of a configurable class (Mage by default) in your party or raid dies, play a configurable sound (Squeaky Toy by default, or the "Ka-ching!" sound). Optional hostile and friendly death triggers are for testing and require a readable GUID and a matching visible unit token; secret values cannot be matched.

### Travel Enhancements (`travelenhancements`)

Select **Chocobo Theme** in the music dropdown and independently enable **Use music in Travel Form** or **Use music while mounted**. Both checkboxes are off by default. The separate shifting-sound dropdown defaults to **Chocobo Wark** for Skyborne and **Off** for other races; choose **Off** or **Chocobo Wark** explicitly to override that default. The default follows the current character's race, while an explicit choice is account-wide. The wark plays when entering druid Travel Form. The theme loops while either enabled condition applies. It uses the game's music channel and replaces other `PlayMusic` playback; when neither condition applies it stops the current addon-played music. Other forms do not trigger the shifting sound. Playback and detection still need verification on Forever.

### Extra Attack (`extraattack`)

When the player gets an extra attack (Windfury, Hand of Justice, Ironfoe, Sword Specialization, etc.), play a sound and track a combo streak on-screen. The combo text arcs rightward on each qualifying hit, then fades after the movement and streak window finish. Its position, movement time, and fade time are adjustable in Options. Detection uses early main-hand `PLAYER_SWING` events as a heuristic for extra attacks and `SPELL_UPDATE_COOLDOWN` for Windfury Totem (one hit per proc; each totem rank uses its own proc spell: 8516, 10608, 10610) and Windfury Weapon (two hits per proc; rank spells 8232, 8235, 10486, 16362, plus proc spell 439440). The optional, experimental "Count Seal of Command procs" setting is off by default and counts a cooldown update for observed proc spell 20424 as one extra attack; seal activation and Judgement spells are ignored. Whether other ranks use the same proc ID on Forever still needs in-game verification. Unusual swing timing may affect the swing-based detection. Multiple hits play a staggered, rising sound cascade after a short settle window. The minimum extra attacks for sound and text is adjustable from 1 to 10 (default 1); only hits in the same burst count toward the threshold. Text appears as soon as the burst qualifies and shows the full combo streak, including hits from smaller bursts. A burst settles after 0.15 seconds without another hit, independently of the combo streak window.

Optionally enable **Yell on extra attack bursts** and enter a **Yell message** in Options. It is off by default and sends the message once per qualifying burst, using the same minimum-hit threshold as sound and combo text. The default message is `Extra attack!`; an empty message resets it to the default. Yells are visible to nearby players, subject to client and server chat restrictions. `/saboton extraattack test` also contributes to a burst that may yell.

### Lava Swim (`lavaswim`)

Use **Show lava swim timer** in Lava Swim Options to turn it on or off, or use `/saboton lavaswim` to toggle it (`on` and `off` also work). To create a macro button, type `/macro`, choose New, name it and choose an icon, then enter `/saboton lavaswim` in its body. Drag the macro to an action bar and click it to toggle the timer. The timer starts off and resets on reload. Once enabled, wait for a fire-damage tick to synchronize; the bar counts down, and the jump marker shows when to jump (0.7 seconds remaining by default). Stay near the lava surface where jumping is possible. If a jump is detected, the next two-second cycle starts at the predicted tick; otherwise the display returns to waiting. Adjust the marker and unlock the draggable bar in Options; Alt-drag also works out of combat.

**Bar color** in Lava Swim Options offers **Dark red (original)** (the unchanged default), **Bright red**, **White**, and **Green**. Bright colors use a solid fill rather than the original dark texture. Text has a black outline, and the jump marker is green except on a green bar, where it turns black for contrast. Color changes apply immediately without resetting the timer and are saved with your settings. In fallback Options, click the color button to cycle through the presets.

Inspired by [Avoid lava damage](https://wago.io/AvoidLavaDamage), the timer uses its two-second cycle and 0.7-second default marker. The user reports that lava jumping worked in a Forever in-game test; other conditions have not all been verified. `UNIT_COMBAT` identifies fire damage, not its source: unrelated fire damage can falsely start or reset the timer. Secret or unavailable event fields, a missed jump, latency, or different server timing can invalidate it. Successful jumps have no damage event to confirm the predicted phase, so the bar remains an estimate and cannot guarantee damage avoidance. `/saboton lavaswim status` reports registration and whether it is waiting or using an estimate.

### Chat Tabs (`chattabs`)

When **Hide chat buttons** is enabled, scrolling controls still show while a window is scrolled away from the bottom, including its return-to-bottom button. They hide again when that window returns to the latest messages, but hiding waits until the left mouse button is released so scrollbar drags can finish normally. Tabs, input and other buttons keep their independent hiding behavior.

On the Chat Tabs settings page, optionally hide each chat window's tab until the cursor is over that window or its tab. You can also hide the chat input box while it is not focused; it appears when you start typing and hides again when focus leaves. Focused input stays fully visible while typing. **Hide chat buttons** separately hides and disables the standard chat menu, channel, voice, quick join and scrolling controls until turned off. These options are off by default; addon-provided buttons are not included. The **Chat message font** and **Chat message font size** controls affect messages in active chat windows, not tab labels. Font defaults to each window's original font. To change message size, enable **Use custom chat message font size** (off by default) and adjust the slider; turning it off restores each window's size from when the override was enabled. With size override off, changes made in the game remain in effect even if a custom font is selected. Font and size are restored to their pre-override values when disabled during the current session. Previously saved font selections now apply to chat messages, while the size override remains off until enabled.

For Guild Discord chat, enter `GD`, `Discord`, or your own label in **Guild Discord label** and press Enter. Clear the field to restore the default. Alternatively, use `/saboton chattabs discord GD` or `/saboton chattabs discord default`. Labels are limited to 24 bytes and cannot contain brackets, `%`, or `|`. This changes the client's Guild Discord format, not message content; it needs in-game verification with Prat and other chat addons. Prat's Channel Abbreviations handles joined numbered channels separately; Guild Discord is not listed there. Saved settings are subject to the Forever limitation in [Configuration](#configuration).

`/saboton chattabs` toggles tab hiding, `/saboton chattabs enable|disable` sets it explicitly, and `/saboton chattabs status` reports the tab-hiding setting. Use `/saboton chattabs font <default|friz|arial|morpheus|skurri>` and `/saboton chattabs size <8-24|default>` to change message appearance, including when native Settings is unavailable. The feature has had basic in-game testing on Forever; not every chat configuration or addon interaction has been verified.

To stop the entire module, turn off **Chat Tabs** under Options > Modules or use `/saboton modules chattabs off`. Its polling and focus hooks stop immediately; reload for a complete shutdown. Secret input-focus values are not tested as booleans: the input is kept visible and a warning is printed.

### Tank Helper

Miss Alerts, AoE Taunt and Disarm share the **Tank Helper** Options page and module switch. Open it with `/saboton options tankhelper` or `/saboton tankhelper settings`; the fallback window has separate pages for its sections. The module switch applies to all three after reload, while each feature has its own enable toggle. Timer commands also work under `/saboton tankhelper aoetaunt ...` and `/saboton tankhelper disarm ...`. Existing feature commands and settings remain available. Previously disabled AoE Taunt or Disarm modules migrate to disabled feature toggles.

AoE Taunt and Disarm icons use Blizzard's clockwise radial cooldown sweep alongside the remaining-seconds text. The dark overlay clears as the timer runs; the text stays above it. Positioning previews have no sweep.

### AoE Taunt (`aoetaunt`) - experimental

Your successful Challenging Shout (warrior) and Challenging Roar (druid) casts show the spell icon with a 6-second countdown. This is an estimate from the cast, not confirmation that any target was hit or remains taunted; immunity, misses, early removal and timing differences are not tracked. A new cast replaces the previous countdown. Reloading or disabling the timer clears it without an expiry announcement.

The timer is enabled by default, with the icon near the default landing point of the Ka-Ching animation. In the **AoE Taunt** section of Tank Helper Options, adjust the icon size and position lock, and optionally enable separate Say announcements for use and estimated expiry; both announcements are off by default and visible to nearby players. Use **Show / hide icon preview** or `/saboton aoetaunt move` to position it: drag while unlocked, or Alt + left-drag while locked, out of combat. `/saboton aoetaunt options` opens Tank Helper settings, including the fallback window. Settings and position persist subject to Forever's SavedVariables limitation; the preview and active timer do not.

The warrior cast event was observed in combat on Forever; the druid spell and both visuals and announcements still need live verification. Restricted or missing cast events cannot start a timer, and unavailable spell icons use a question mark.

### Disarm (`disarm`) - experimental

A successful player cast of warrior Disarm (676) starts an **estimated** 10-second icon countdown, after a 0.1-second wait for failure events. The duration is based on the Classic spell and needs verification on Forever. The icon defaults just right of the AoE Taunt icon. Position, size and lock are independent; use `/saboton disarm move` to show the preview and drag out of combat, or `/saboton disarm options` for native or fallback settings. The timer is enabled by default; separate Say messages for the estimated use and expiry are off by default. Active timers and previews do not persist.

The timer is **not proof Disarm landed**: target aura reads were blocked in combat during testing. The addon cancels a pending estimate and reports a possible failure when the current target reports MISS, DODGE, PARRY, RESIST, IMMUNE, EVADE or DEFLECT within 0.1 seconds after the cast, or when the observed no-weapons UI error (57) occurs within 0.1 seconds before or after it. A target change or another cast by you cancels the pending estimate. These events cannot be attributed reliably: unrelated attacks or errors can suppress a valid timer, while delayed, reordered, secret or missing events can leave a timer running after a failure. The countdown does not detect early removal, target death or duration modifiers, and continues if you change targets after it starts. The failure correlation and visuals need live verification.

For testing, `/saboton missalerts start` logs casts, target combat outcomes and UI errors with timestamps; `/saboton missalerts status` reports counts, and `/saboton missalerts stop` ends the probe. Review output for names before sharing.

### Miss Alerts (`missalerts`) - experimental

During the first 20 seconds after you enter combat, an enabled-by-default alert plays HUAGH and shows the ability and outcome in text that arcs left when a tracked player cast is followed within 0.01 seconds by a `MISS`, `DODGE`, or `PARRY` on your current target. In Options, choose the sound (HUAGH, impact thud, bell, ka-ching, squeak or none) and adjust the text's position, movement and fade times. Enable **Announce misses in Say chat** to send the ability and outcome in SAY chat, creating a speech bubble above your character visible to nearby players; it is off by default. `/saboton missalerts say` toggles this option. The combat window, tracked spells, sound and text can also be toggled or changed. `/saboton missalerts test` previews the configured sound and text without sending a chat message; `/saboton missalerts enable` toggles alerts. The default list covers Shield Slam ranks 23922-23925 and Revenge ranks 6572, 6574, 7379, 11600, and 11601. The old `/saboton tankhelper` command remains an alias, and existing settings are retained.

In the Miss Alerts section of Tank Helper Options, choose **Manage spells...** to view the tracked spells grouped by name. Enter a localized spell name or an ID and select **Add**; **Remove** removes the displayed spell and all of its listed entries. Names track all ranks with that name, including ranks learned later, by comparing the client's readable localized spell names at cast time; different abilities sharing a name also match. An ID tracks one specific rank. The editor marks all-rank entries and counts individually tracked IDs; unresolved names appear as spell IDs. The editor is also available via `/saboton missalerts options` and the fallback options window.

For example, `/saboton missalerts add Revenge` adds all ranks via chat. `/saboton missalerts remove Revenge` removes all matching named and individual-rank entries; supplying an ID instead removes only that individual ID, not an all-rank entry. `/saboton missalerts spells` lists each tracked ID and all-rank entry. If names are unavailable or restricted, name-matched casts may be missed and the addon reports the limitation; try the exact name from your spellbook out of combat or use an ID.

Set the alert window slider to its far-right position, **Unlimited**, to keep alerts active for the whole combat instead of stopping at 120 seconds. Values from 1 to 119 limit alerts to that many seconds. The command `/saboton missalerts window 120` selects Unlimited too. A saved 120-second setting from an earlier beta now means Unlimited.

**Attribution is an experimental timing heuristic, not a confirmed combat-log result.** Forever's `UNIT_COMBAT` does not identify the attacker or ability. A coincident auto-attack or another player's attack may cause a false alert, while a later, reordered, secret or missing event may be missed. A target change, another cast by you, or the first target outcome consumes or clears the pending match. Only a combat-entry event observed after loading starts the timer; reloading or enabling mid-combat does not restart the window. Alerts are not guaranteed and may need adjustment based on in-game testing.

The opt-in, session-only diagnostic remains available. It prints timestamped player `UNIT_SPELLCAST_SUCCEEDED`, target/player `UNIT_COMBAT`, `COMBAT_TEXT_UPDATE`, `UI_ERROR_MESSAGE`, target changes, and combat boundaries, including readable event arguments or `<secret>`. It does not register the restricted combat-log event. It reports unsupported event registrations and caps live output at 120 lines; status counts continue after the cap. Event arguments may include names or other game information, so review chat output before sharing it.

1. Out of combat, run `/saboton missalerts start`. Fight a mob solo, keeping it targeted; avoid other attackers so the trace is easier to interpret.
2. Cast Shield Slam and Revenge, and note the visible result of each cast, especially misses, dodges, and parries. Record successful hits too. Optionally use `/saboton missalerts mark` in a macro to insert a timestamped marker.
3. Run `/saboton missalerts status`, then `/saboton missalerts stop`. Share the relevant timestamped lines, status, and the actual observed outcomes. Repeat with another player attacking the same target to test whether events can be attributed reliably.

Times are relative to probe start; `combat=...` is relative to the most recent combat-entry event observed after starting the probe. Starting while already in combat does not establish a probe combat start time. Counters include events filtered out of the live trace, such as other units' casts. Probe results are not saved across reloads; alert settings are saved subject to Forever's SavedVariables limitation.

### Gathering Timer (`gather`)

Starts two countdown bars (min and max respawn) when you loot a tracked ore or herb node. It is off by default and can be enabled in Options or with `/saboton gather enable`. Direct node-spawn detection is not possible on the Forever client (no game-object enumeration, no spawn event, no minimap-blip read), so it's timer-based: the loot of a tracked gatherable is the trigger. The min bar ("node may be up") and max bar ("gone / taken") are independent — each can be toggled off, has its own duration, and plays its own sound (bell chime and impact thud by default). The bar frame is movable (drag while unlocked, out of combat only), resizable, and can fill horizontally or vertically. Each gatherable (Thorium, Black Lotus, etc.) can be toggled on or off individually.

**Gathering celebrations:** While the module is enabled, receiving an enabled item from a game-object loot window plays its chosen sound and shows a brief, non-interactive sparkle burst. Arcane Crystal (12363), Fel Crystal (248819), and Black Lotus (13468) are enabled by default with Ka-ching; other listed or custom gatherables default off. Each item has its own toggle and sound in Options, independent of whether its respawn timer is tracked. Choose **No sound** for sparkles only. Use `/saboton gather testcelebration Fel Crystal` to preview an item's effect and sound without gathering it, even when the module or that item's celebration is disabled.

Celebrations wait for a localized self-loot chat message and a matching item previously seen in a game-object loot window; merely opening a node does not trigger them. Duplicate loot-window events do not repeat the celebration. A message arriving within two seconds of closing the window can still match. If the client hides the loot source or self-loot message, the celebration cannot be confirmed; in-game behavior still needs verification on Forever. Custom gatherables added through the command become available in Settings after reloading the UI; the slash commands work immediately.

### Mob Spawn Timer (`mobtimer`) - experimental

Open `/saboton mobtimer options` to add or edit up to 30 unique mob names with minimum and maximum durations in seconds. Use the sliders for coarse adjustment or type exact values from 1 second to 7 days, then press Save. The Settings page also has a management button; the fallback options window has a launcher. To add the current creature directly, use **Add target** in the editor, **Add current target to mob timer** in the minimap menu, or `/saboton mobtimer target`. Its readable name and creature GUID are required; duplicates are rejected. New entries default to 10 and 15 minutes (600 and 900 seconds) and can be edited afterward. Adding a target tracks it but does not start a timer until a death is detected or it is started manually.

Automatic death detection is enabled by default for configured names. The addon observes readable creature names and GUIDs from target, focus, mouseover, nameplates and boss tokens, then starts the matching timer when `UNIT_DIED` supplies that GUID. Matching is exact and case-insensitive; enter the name as shown by your client. Recently observed identities are retained for up to 30 minutes (bounded to 256 identities), so the mob need not remain targeted. The death event must reach your client, and both its GUID and an observed matching identity must be readable. An unobserved, out-of-range, phased or secret mob may be missed; duplicate death events for a GUID are ignored for up to 30 minutes. Use `/saboton mobtimer status` to see registration and session counters; `/saboton mobtimer enable` toggles detection. If event registration fails the addon reports it, and manual timers remain usable. Automatic detection still requires in-game testing.

Select an entry with the arrows and use **Test 5s/10s** or **Start manual** to preview two bars. Multiple mobs can run concurrently; a new detected death or manual start for the same entry replaces its timer. This is one timer per name, not per spawn location or creature instance. Editing an entry does not change its running timer, and removing it clears its timer. Timers are estimates only and do not detect respawns. Settings and entries are saved, but active timers and observed identities do not survive reload. Unlocking shows a draggable placeholder when no bars are visible; dragging is disabled in combat. Appearance, sounds and minimum/maximum visibility are separately configurable from gathering.

Commands: `/saboton mobtimer target`, `enable`, `status`, `add <name> <min seconds> <max seconds>`, `edit <name> <min> <max>`, `list`, `test <exact name>`, `start <exact name>`, `remove <exact name>`, `clear`, `lock`, `unlock`, `width <60-500>`, `height <8-60>`, `orient <h|v>`, `minbar`, `maxbar`, `minsound <key>`, and `maxsound <key>`. Sound keys are `none`, `ding`, `thud`, `kaching`, `squeak`, and `huagh`.

### Mob death probe (`mobprobe`) - experimental

This session-only diagnostic compares `UNIT_DIED`, `UNIT_HEALTH` / `UNIT_FLAGS`, and a half-second `UnitIsDeadOrGhost` poll for a manually watched target. It does not start spawn timers or save its results. Event registration is attempted only when started; the restricted combat-log event is never registered.

1. Run `/saboton mobprobe start`, target a **living** mob, then run `/saboton mobprobe watch`. Check that the reported GUID is readable and the initial state is alive.
2. Kill it while targeted. Run `/saboton mobprobe status` and note whether `UNIT_DIED` matched, a unit event reported a transition, and polling reported a transition.
3. Repeat with a new living target and `/saboton mobprobe watch`: let another player kill it, or remove your target while its nameplate remains visible. Finally try a kill after the watched mob is no longer visible. Compare the output; "cached identity matched" means the event matched the GUID captured at watch time, but no current token was found.
4. Run `/saboton mobprobe status` before `/saboton mobprobe stop` and share the output and the test conditions. Counts are cumulative since `start`, including unrelated unit events; stop and start between scenarios for separate counts. Live messages are capped at 40 per session. A secret or missing GUID cannot be matched, and a dead observation after an unreadable state is not proof of an observed death transition.

The probe prints the watched name and diagnostic results in chat but does not print GUIDs. Review chat before sharing it. `/reload` stops the probe and discards results. No result guarantees detection of distant or unobserved deaths, or that a timer predicts an actual spawn.

### Tank Target (`tanktarget`)

Nameplate unit tokens are read from `namePlateUnitToken`, then `UnitFrame.unit` (observed on Forever instance plates), with numbered-plate lookup as a final fallback. This allows other tanks' targets to be matched without selecting those mobs yourself when the client exposes a usable token and permits native secret visibility.

**Hostile targets only** is enabled by default in Options; toggle `/saboton tanktarget hostile` to change it. It hides the shield, initials, and threat text on non-enemy targets using the game's `UnitIsEnemy` check, not merely whether a unit can be attacked. Unknown hostility is hidden; secret hostility uses native visibility when supported. The setting is saved; existing saved preferences are preserved.

For groups without a tank, turn off **Guess a tank when no group tank is assigned** in Options or toggle `/saboton tanktarget guess`. This stops the threat-holder, recent-threat and only-tank-capable-class guesses, so a DPS Warrior, Paladin or Druid is not automatically marked as a tank. Manual selection, assigned TANK roles (including cached roles), main-tank assignments and the separate solo-pet setting still work. The option is saved and defaults on to preserve existing behavior. With no detected tank, current-target-only threat is hidden; the separate all-nameplate threat option still works.

When a tank is detected, an optional label shows **your threat on your current target**, for example `Threat 75%`, even if the tank targets another enemy or has no target. Tank initials belong to the separate shield, not this percentage. Enable **Show threat on all nameplates** (saved, off by default) to query each visible plate's own mob, even without a detected tank. The master threat toggle and hostile-only filter still apply. Both modes require a living, attackable unit: `UnitCanAttack` and `UnitIsDeadOrGhost` suppress labels on interactable objects, friendly units, and corpses without comparing restricted health values. Missing unit tokens or unknown eligibility hide the label; unavailable threat on an eligible unit still shows gray `?`, never a copy of your current target's percentage. Secret eligibility uses separate native visibility gates, preserving the tank's threat/lead selection; unsupported or rejected checks hide the label and report the error. This filter affects threat labels, not tank shields or the forced-shield diagnostic. By default, non-tanks see scaled threat (100% means pulling aggro): green below 50%, yellow from 50% through 80%, red above 80%. Raw mode instead compares your threat with the current aggro holder. Readable, confirmed DPS aggro shows red `AGGRO`; when the aggro flag is secret, the percentage remains displayed without guessing.

**Nameplate threat position** selects the original position above the shield (default) or a top, bottom, side, or center position relative to the health bar. If no bar is found, the plate is used instead. **Show movable current-target threat** adds a separate, off-by-default label that works without a nameplate or detected tank and uses the same threat and hostility filters. Unlock its position in Options to drag the label or its idle preview out of combat, then click **Lock**; unlock it again in Options. Alt-drag also works while locked. The position and settings are saved, subject to Forever's SavedVariables limitation.

For rendering diagnostics, `/saboton tanktarget testshields` forces a shield labeled `TEST` on every enumerated nameplate. It bypasses tank detection, target matching, unit-token requirements, and hostile filtering, and suppresses threat labels during the test. The module must remain enabled. Run the command again to restore normal display; this diagnostic resets on reload and is not saved. If only your current target renders a forced shield, the remaining problem is in rendering/plate enumeration rather than tank matching.

If you are the selected/manual tank or have the TANK role and hold aggro, the label becomes `Lead 140%`: your raw threat relative to the next-highest unit. **140% means 1.4 times their threat, not 140% extra**. Lead colors are red below 120%, yellow from 120% through 150%, green above 150%. A tank who loses aggro sees `Threat` with raw threat and tank colors, so low threat stays red. A DPS pulling aggro never switches to reassuring tank colors. A readable player TANK role is remembered while the role is hidden.

The display toggle, percentage mode, and both pairs of thresholds are available in Options and through the commands below. Moving one Settings boundary past the other adjusts its neighbor to keep them ordered. Unknown/unavailable threat (including a readable zero lead with no competitor) shows a gray `?`; threat is never cached. Secret percentages go directly into native formatted text and use neutral white instead of threshold colors: Forever rejects secret inputs to addon color curves. Secret aggro-holder booleans select two overlapping labels through native alpha. Restricted rendering still requires in-game Forever validation. Unsupported events and update/render failures are reported once per distinct error, or on every occurrence with debug enabled. Secret target matches are hidden on clients without native boolean alpha support rather than marking every candidate plate.

The shield has the detected tank's first-name and surname initials beneath it: `L.J.` for Leeroy Jenkins or `A.R.` for Agg Rend. Like Spy Enhancement, it treats the second return from `UnitName` as a surname only when `RegionalUniqueNamesEnabled()` is true; combined `First Last` and `First-Last` names are also supported in that mode. Realm names are not used as initials. An unavailable surname leaves the first initial alone (for example `L.`); an unreadable first name uses `?` rather than another tank's initials. Accented initials are preserved. The shield and halo are neutral white; a breathing pulse means you share the tank's target, not that the tank holds aggro. Only the threat text uses green/yellow/red safety colors. Initials hide with the shield, independently of the threat-text toggle. Raid-marker tinting has been removed: Forever returned secret marker indices even outside combat and rejected their use in addon color curves.

When matches are readable, multiple tanks targeting the same mob share **one shield with a comma-separated initials list**, for example `A.Z., L.J.`. Restricted matches instead use individual shield-and-initial rows whose visibility is controlled by the game. Fixed row slots can leave gaps: Lua cannot inspect secret visibility to compact the list. Tanks targeting different mobs get separate shields. Initials are sorted by readable full name so roster-slot changes do not shuffle the list. All detected role tanks are cached individually while their roles are secret; readable role changes and departures remove them. `/saboton tanktarget status` lists every tracked tank.

Marks tanks' current targets, not the mobs' targets or aggro holders. Detection runs in priority order: a manually picked tank (`/saboton tanktarget tank <name>`, tracking only that tank), all assigned TANK roles (including cached roles), all old-school main-tank assignments when no role tanks are available, then a single heuristic tank from threat (Warrior/Paladin/Druid or a pet, remembered for 15 seconds), the only tank-capable class in the group out of combat, or your own pet while solo (toggleable). Matching prefers direct tank-target plate lookup. If unavailable, your current plate uses `UnitIsUnit("target", tankTarget)` directly; other plates use readable GUIDs then nameplate-token comparisons. Secret booleans go directly to native `SetAlphaFromBoolean`, on the main shield for one tracked tank or on individual rows for multiple tanks. This does not read or reconstruct secret values. If Forever rejects native visibility, that shield or row is hidden and the error reported; your threat label remains independent. A secret boolean being available does not guarantee the client allows an addon to render it; instance support still needs in-game validation, including a sole remote tank. The mark is parented to the plate itself and anchors to whatever health bar is visible, so it survives nameplate addons (Plater, ElvUI, KUI, TidyPlates). The enabled state, solo-pet handling, and mark size are configurable in Options. Credit: the tank-target detection and secret-safe matching logic is based on the ScryWoW addon, which had this feature first.

### Spy Enhancement (`spyenhancement`)

Adds manual, bidirectional guild sync for Spy's existing player KoS and watched-guild lists, with optional player KoS reasons. It compares content fingerprints, requests missing/different records, and confirms an exchange only after peer acknowledgment. Combat and chat restrictions defer sending and imports; throttling and lost acknowledgments use bounded retries. An offline or restricted peer may require another manual sync.

Use Spy's UI and commands to manage those lists. There is no second KoS list, guild list, or list editor; the Saboton dashboard controls synchronization and can remove tracked imports. Imports are additive: existing entries/reasons are preserved, and other players cannot delete your entries. **Names are shared by default. Share KoS reasons is off by default; enabling it also publishes player preset reasons and custom Other text to guild peers. Guild reasons and unrelated metadata are not shared.** Removing an imported entry in Spy suppresses its return on subsequent syncs; `allowsync` or manually re-adding it permits sharing again.

Incoming player reasons only fill an absent or empty reason table, including when both clients already have the target. **Any non-empty reason on the receiver wins in its entirety**: no merging, replacement, or remote clearing, even if it differs from the sender or was imported earlier. The only exception is our own unchanged names-only placeholder, which can be filled when a sender later shares the actual reason. The decision is made when applying the record, so local edits during a transfer (including edits to a placeholder) are protected. Receiving reasons is enabled with guild sync independently of outbound reason sharing. Turning sharing on or off cancels pending local work; start a fresh sync afterward.

Newly received reasons display as **Guild: description** in Spy's reason column, alerts, and enabled reason tooltips. Preset labels (retained in the sender's language) and custom text are rendered together under the receiver's localized Other field; they are not selected as local preset checkboxes. Names-only imports show **Guild: imported KoS (no shared reason)** when there is no existing local reason. Original wire reasons are saved separately so forwarding does not accumulate prefixes, publish placeholders, or change content fingerprints. A local edit is shared as the user's new reason instead. Existing reasons from older builds are not relabeled because their authorship cannot safely be inferred.

Sync allows at most 64 reasons per player, 512 bytes per preset label, 2,048 bytes of custom text, and 4,096 bytes for the complete encoded reason field (hex encoding and headers count toward this total). Unsupported/oversized reasons fail visibly rather than being truncated. Leaving sharing off still permits names-only sync of those entries.

**Remove imported KoS** on the dashboard defaults to removing only player memberships recorded as imported by this module, including tracked imports from older betas without a Guild label. It cancels local sync work and suppresses removed names so another sync does not immediately restore them. In this default mode, local entries (even with a `Guild:` note), names already local before a sync, later explicit re-adds through Spy, private reasons, other player metadata, and watched guilds remain intact. Removal is unavailable during combat/chat restrictions and works with guild sync disabled. Use **Allow again** for one name or **Allow all** to permit every suppressed player and guild name on a future sync; neither action imports names immediately. With Spy's **Share KoS Between Characters** enabled, Spy's normal cross-character removal tombstones also apply. Untracked historical entries are never guessed from note text.

For older **untracked** imports, optionally check **Include suspected old imports (N candidates)** before pressing Remove. Candidates have no zone, level, or class (all three fields absent or empty, including missing player data). **This is a heuristic, not proof: Spy can also create local name-only KoS entries, so review Spy's list before opting in.** Known explicit local additions/re-additions observed by this addon are excluded and remembered across reloads. Any non-empty zone, level, or class excludes an untracked entry. Reasons do not affect candidacy and existing notes are preserved. The checkbox defaults off, is not saved, and resets after cleanup or reopening the panel; slash-command cleanup remains tracked-only. Metadata is checked again at removal time, and removed candidates receive the same future-sync suppression as confirmed imports.

Player imports populate both Spy's KoS membership and the player metadata/KoS marker used by its menu, including its central character-sharing store when enabled. Beta.5 also repairs incomplete metadata left by earlier imports after settings restoration, or once local restrictions clear. This repair preserves existing metadata and KoS timestamps and does not restore names you removed. No fresh transfer is required for names already present and tracked as imports.

All participants need the v4 implementation introduced in `0.3.0-beta.6` or a later release; old v2/v3 clients cannot participate, even for names-only sync. Exchanges use the guild addon channel, validate the guild roster and Spy list scope, and preserve Forever's `First-Surname` identities and ruleset-wide storage. No automatic login/change sync is implemented, and completion does not mean every guild member has converged. These are guild-channel messages, not encrypted private transfers.

Cyrillic analysis reports Ukrainian-compatible (Є, І, Ї, Ґ) and Russian-compatible (Ё, Ы, Э, Ъ) spelling indicators. These letters also occur in other languages: for example, І appears in Belarusian. Mixed indicators, shared Cyrillic letters and non-Cyrillic names are inconclusive. The results are not probabilities, evidence of nationality, or instructions to attack. To check a target, put `/saboton spyenhancement checkcyrillic` in a macro. It reports the first name, the surname when Forever's regional-name mode is enabled, and the currently available guild name separately; guild clues describe the guild, not necessarily the player. Restricted or unavailable data is reported rather than guessed. The command does not attack or alter Spy lists.

#### Sync quick start and recovery

1. Install Spy and Saboton Essentials `0.3.0-beta.6` or a later release (v4 protocol) on both clients. Both characters must be in the same guild and use the same Spy ruleset/list scope.
2. Open `/saboton spyenhancement options` on each client and leave **Enable guild sync** checked. This enables replies and imports as well as manual starts.
3. Press **Sync Now on one client**. Either client can initiate, regardless of which has more entries; the exchange is bidirectional. Discovery normally takes at least 12 seconds after its first message is submitted, followed by paced transfers.
4. Wait for a confirmed exchange. For example, 9 targets on one client and 1 already shared target on the other should leave both with 9, unless a missing name is locally suppressed.

To send player KoS reasons, check **Share KoS reasons** on the sending client before starting. The receiver can leave that sharing option off; its existing non-empty reasons still take priority. Reason-only updates do not increase the imported-name count. Different preserved reasons can produce another record exchange on later syncs; confirmation means the receiver accepted its local-wins policy, not that conflicting reasons became identical.

If a reason is missing, verify sharing is enabled on the sender and start a fresh sync; names-only sync does not include descriptions. Inspect Spy's KoS statistics **Reason** column. For mouseover reasons, also enable Spy's **Display KoS Reason** option. A pre-existing receiver reason deliberately blocks incoming descriptions.

Repeated button presses do not create additional rounds while work is active. Simultaneous initiators use deterministic ordering; discovery is bounded to 32 peers. This does not elect a permanent guild leader or automatically distribute the final union back to every participant.

| Status or symptom | Meaning / next step |
| --- | --- |
| Queued / offering / responding | Discovery is in progress, not confirmation of a transfer. An abandoned responder returns to idle after 3 unrestricted local minutes. |
| Deferred: combat/chat restriction or chat lockdown | Leave the request queued; it resumes when the local restriction clears. |
| Known peers: 0 | No previous confirmed peers are recorded; this is not a count of clients currently detected online. |
| 0 queued bytes | No session payload bytes are queued. Discovery messages and outstanding replies are not included in this number. |
| No confirmed peers / peer timeout | Check that the peer is online, enabled, updated, in the same guild/scope, and unrestricted; then retry manually. |
| Disconnect / cancel / reload | Already applied imports remain; partial exchanges are not reported as confirmed. Reload clears network work, so initiate a fresh sync afterward. |

Unresponsive sessions are released after 3 minutes without a new valid page or matching acknowledgment, or sooner when the roster explicitly reports a disconnect. Local combat/chat pauses do not consume the progress timeout; remote restrictions can still cause the other client to time out. There is also a two-hour absolute lifetime. Other available peers can continue, without an automatic retry loop.

For troubleshooting, enable `/saboton spyenhancement debug` on both clients **before** starting a fresh sync. It immediately prints identity/roster/state information, then logs sends, receives, and rejection/arbitration decisions, capped at 200 lines per enable. Capture both clients' output and `/saboton spyenhancement status`. Run the debug command again to disable it; logging is not restored after reload. Logs include character identities and guild scope, so review them before sharing.

### Options (`options`)

Each module settings page starts with its separate **Enable ... module (reload required)** switch, above a divider; this controls the whole module, not just an individual feature. Disabled modules retain their page's switch for re-enabling. The **Modules** overview also lists every feature module, including the minimap button and diagnostic probe. All modules remain enabled by default, independently of their feature-specific toggles. Changes require a UI reload to fully take effect; Chat Tabs also stops immediately when switched off. Disabled modules do not initialize or accept their feature commands after reload, and their settings are retained for re-enabling. The options UI remains available. Use `/saboton options modules` to open the overview, `/saboton options chattabs` for Chat Tabs, or `/saboton modules <module> on|off|status` (for example `chattabs` or `missalerts`). Saved module switches share the SavedVariables limitation described below.

**Moving trackers and alert text:** Alt + left-drag moves visible Gathering Timer, Mob Spawn Timer and Party Cooldowns windows out of combat, without changing their position locks. Ordinary left-drag still requires unlocking; unlock idle timers to show their placeholders. For Extra Attack and Miss Alerts, use **Show / hide text anchor** in their Settings subpages, the fallback Options positioning buttons, or `/saboton extraattack move` / `/saboton missalerts move`. Alt-drag the stationary anchor to choose the animation's starting point; toggle it again to hide it. Positions persist using the existing settings, including the text sliders' bounds and 10-unit grid; the positioning overlay is session-only and does not enable alerts. Blizzard chat windows, nameplate marks and minimap-button movement are unchanged.

When Blizzard's Settings API is available, configurable modules use native controls under Game Menu > Options > AddOns > Saboton Essentials. The main Saboton Essentials page contains the minimap-button and Wowhead creature-menu toggles; configurable modules, including Chat Tabs, have subpages. Dependent controls gray out when unavailable without losing their saved values. Without that API, `/saboton options` and the minimap button open a smaller panel with general toggles, Extra Attack text sliders, and launchers for Spy sync, the mob timer, and Tank Helper settings; use slash commands for other settings.

Spy Enhancement's Settings subcategory uses native sync, reason-sharing, and notification checkboxes with explanatory tooltips, just like the other modules. **Manage guild sync...** opens a separate live management window; routine **Sync Now** / **Cancel** actions are separated from **Import cleanup**. The window shows live state/list/import counts/requested-name progress, last confirmed exchange, **Remove imported KoS**, and a paged suppressed-name list with **Allow again** and **Allow all**. `/saboton spyenhancement options` or `/saboton options spyenhancement` opens Spy's Settings page. Without Settings support, those commands open the management window with preferences included; the shared fallback options also have a launcher. Allowing names does not immediately import them; run another sync. Progress is per active exchange, not a promise of guild-wide convergence.

### Minimap Button (`minimap`)

A draggable minimap button (Thunder Clap icon) that opens Options on left-click. Right-click for **Unlock bar movement** or **Lock bar movement** and to add the current target to the mob timer. Unlocking affects both the Gathering and Mob timer frames, showing placeholders when they have no visible timers; drag each with the left mouse button outside combat. If their lock states differ, the menu offers to unlock both. Locking hides idle placeholders without stopping timers. The button can be dragged around the minimap and hidden via a checkbox in Options or `/saboton minimap`. If the client menu API is unavailable, the individual `/saboton gather lock` / `unlock` and `/saboton mobtimer lock` / `unlock` commands remain available.

### Wowhead Creature Link (`wowhead`)

Enable **Show Wowhead link in creature menus** on the main Saboton Essentials options page (off by default), then right-click a creature's target or focus portrait and choose **Copy Wowhead link**. The popup selects its WoW Forever NPC page address: press Ctrl+C, then paste it into your browser. The addon does not automatically copy the address or open a browser. `/saboton wowhead` shows the link for your current target even when the menu option is off or portrait menus are unavailable.

The link uses the creature ID from its GUID; it does not import loot data. If a GUID is secret, unavailable, or unrecognized, the addon reports the reason. Wowhead may not have a page for every creature. The feature has been confirmed working in game; focus portraits, restricted GUIDs, and other client conditions have not all been independently verified.

## Installation

Extract the ZIP so the `SabotonEssentials` folder is under the active client's `Interface\AddOns` directory. For Forever, for example:

```text
World of Warcraft\_forever_\Interface\AddOns\SabotonEssentials\
```

Restart the game or run `/reload`.

## Configuration

The addon includes `Media\squeak.mp3`, `Media\kaching.mp3`, `Media\HumanMaleAggroA.ogg`, `Media\clear-bell-chime.mp3`, and `Media\impact-thud.mp3`. Missing or unsupported sound files produce a chat warning.

Settings, custom gatherables, and frame positions are stored in the account-wide `SabotonEssentialsDB` SavedVariables database, except consumables settings and position, which use the per-character `SabotonEssentialsCharDB`. WoW writes them on `/reload` or a normal logout and restores them when the addon loads. The addon kit documented a bug in Forever beta build 1.60.1.69893 where the client writes SavedVariables but does not load them again; its status on later builds is not established here. On an affected build, these settings can still reset despite being saved. There is currently no built-in workaround.

Native Options includes brief explanations beneath selected controls, including the Miss Alerts combat window and Party Cooldowns sharing. AutoGhetto also explains its helper opt-in above the checkbox. The module-specific fallback windows include these descriptions for the controls they expose.

For contributors, the [settings lifecycle](docs/SETTINGS_LIFECYCLE.md) describes initialization, restore, and snapshot behavior.

## Commands

All commands go through `/saboton <module> <command>`.

- `/saboton help` - list available modules
- `/saboton options modules` / `/saboton modules <module> on|off|status` - manage module switches; reload after changing them
- `/saboton autoghetto go` / `cancel` - search for a helper / stop the current search
- `/saboton autoghetto on` / `off` - opt in or out as a helper
- `/saboton autoghetto debug on` / `debug off` - enable or disable session-only diagnostic chat
- `/saboton lavaswim` / `on` / `off` / `status` - toggle or inspect the experimental lava timer
- `/saboton travelenhancements` / `options` / `status` - open travel sound options or report their selections
- `/saboton partycooldowns` - [Party Cooldowns commands](docs/PARTY_COOLDOWNS.md#commands)
- `/saboton consumables` / `options` / `on` / `off` / `status` - open Consumables options, set the bar display, or report its state
- `/saboton chattabs` / `enable` / `disable` / `status` - toggle, set, or report chat-tab hover hiding
- `/saboton chattabs font <default|friz|arial|morpheus|skurri>` / `size <8-24|default>` - change chat message appearance
- `/saboton chattabs discord <label|default>` - abbreviate or restore the Guild Discord chat label
- `/saboton wowhead` - show a copyable Wowhead Forever link for the current creature target
- `/saboton mobtimer options` - open the manual mob-timer editor
- `/saboton mobprobe start` / `watch` / `status` / `stop` - run the experimental mob-death diagnostic described above
- `/saboton squeak status` - print the current trigger and sound configuration
- `/saboton squeak test` - play the configured sound
- `/saboton squeak debug` - toggle debug messages
- `/saboton squeak mages` - toggle the friendly-class-in-party/raid trigger (on by default)
- `/saboton squeak hostile` - toggle playing the sound on any hostile unit's death (off by default, for testing)
- `/saboton squeak friendly` - toggle playing the sound on any friendly unit's death (off by default, for testing)
- `/saboton squeak class <token>` - set which class triggers the friendly-death sound (e.g. `MAGE`, `WARRIOR`); also available as a dropdown in Options
- `/saboton squeak sound <none|squeak|kaching>` - set which sound plays; also available as a dropdown in Options
- `/saboton extraattack status` - print the current enabled state, sound, text, combo window, and combo count
- `/saboton extraattack test` - simulate one extra attack (updates the combo and contributes to the current sound burst)
- `/saboton extraattack enable` - toggle the entire module on/off (on by default); also available as a checkbox in Options
- `/saboton extraattack debug` - toggle swing and burst diagnostics
- `/saboton extraattack window <seconds>` - adjust the combo streak's reset window (default 1 second)
- `/saboton extraattack text` - toggle the on-screen combo text (on by default); also available as a checkbox in Options
- `/saboton extraattack textformat <format>` - customize the combo text, `%d` is replaced with the combo count; also editable as a text box in Options
- `/saboton extraattack xoffset <number>` / `yoffset <number>` - shift the entire combo-text arc horizontally or vertically in UI units; positive values move right or up. Also available as sliders in Options
- `/saboton extraattack sound` - toggle the sound (on by default); also available as a checkbox in Options
- `/saboton extraattack soundkey <none|kaching|squeak|huagh>` - set which sound plays; also available as a dropdown in Options
- `/saboton extraattack minhits <1-10>` - minimum extra attacks in a burst for sound, combo text and yell (default 1); also available as a slider in Options
- `/saboton extraattack stagger <seconds>` - time between the sounds of a multi-hit burst (default 0.09s); also available as a slider in Options
- `/saboton missalerts start` / `status` / `mark` / `stop` - run the session-only ability-outcome diagnostic described above
- `/saboton missalerts enable` / `alertstatus` / `test` - toggle alerts, show settings, or preview the alert
- `/saboton missalerts say` - toggle SAY chat announcements (off by default)
- `/saboton missalerts sound` / `text` - toggle the alert sound or animation
- `/saboton missalerts soundkey <none|ding|thud|kaching|squeak|huagh>` - choose the alert sound
- `/saboton missalerts xoffset <number>` / `yoffset <number>` - position the text arc; `/saboton missalerts movement <seconds>` / `fade <seconds>` - adjust its timing
- `/saboton missalerts window <1-120>` - set the early-combat window in seconds; 120 means unlimited
- `/saboton missalerts spells` / `add <name or ID>` / `remove <name or ID>` - list or change tracked spells; names match all ranks
- `/saboton missalerts options` - open the tracked-spell manager
- `/saboton gather status` - print the current state, active timer, and which gatherables are tracked
- `/saboton gather test` - start short test bars (5s / 10s) without needing a node
- `/saboton gather clear` - stop and hide the current timers
- `/saboton gather enable` - toggle the module on/off
- `/saboton gather debug` - toggle debug messages
- `/saboton gather lock` / `unlock` - lock or unlock the bar frame for dragging (out of combat only)
- `/saboton gather width <px>` / `height <px>` - resize the bars
- `/saboton gather orient <h|v>` - horizontal or vertical fill
- `/saboton gather min <seconds>` / `max <seconds>` - set the respawn window for active and future timers; 0 disables that bar
- `/saboton gather minsound <key>` / `maxsound <key>` - set the expiry sounds (`none`, `ding`, `thud`, `kaching`, `squeak`, `huagh`)
- `/saboton gather celebrate <exact name|id>` - toggle an item's celebration
- `/saboton gather celebrationsound <exact name|id> <key>` - choose its celebration sound from the same sound keys
- `/saboton gather testcelebration <exact name|id>` - preview its sparkles and sound
- `/saboton gather toggle <name|id>` - toggle tracking for one gatherable (e.g. `toggle thorium`)
- `/saboton gather add <id|name> <ore|herb> <min> <max>` - add a custom gatherable
- `/saboton gather list` - list all gatherables and their state
- `/saboton tanktarget status` - print the enabled state, options, manual pick, and the currently detected tank with the detection reason
- `/saboton tanktarget enable` - toggle the module on/off (on by default); also available as a checkbox in Options
- `/saboton tanktarget pet` - toggle treating your pet as the tank while solo (on by default); also available as a checkbox in Options
- `/saboton tanktarget size <12-32>` - set the shield icon size; also available as a slider in Options
- `/saboton tanktarget tank <name|clear>` - manually pick the tank for this session, or clear the pick to resume automatic detection
- `/saboton tanktarget debug` - toggle update-error diagnostics
- `/saboton tanktarget guess` - toggle unassigned-group-tank guessing (saved, on by default)
- `/saboton tanktarget testshields` - toggle session-only unconditional shields on all enumerated nameplates for rendering tests
- `/saboton tanktarget threat` - toggle all threat labels (on by default); shield initials remain visible
- `/saboton tanktarget allthreat` - toggle per-mob threat on all nameplates (saved, off by default); requires threat labels enabled
- `/saboton tanktarget hostile` - toggle hostile-only filtering for the shield, initials, and threat text (on by default)
- `/saboton tanktarget threatmode <scaled|raw>` - choose the non-tanking percentage; tank lead always uses raw threat
- `/saboton tanktarget thresholds <lower> <upper>` - set DPS color boundaries (ordered integers 1-100; default 50 80)
- `/saboton tanktarget tankthresholds <lower> <upper>` - set tank-lead color boundaries (ordered integers 1-500; default 120 150)
- `/saboton spyenhancement sync` - manually reconcile Spy's KoS players and watched guilds with available guild peers; queues while restricted
- `/saboton spyenhancement options` - open the sync dashboard, including fallback UI when needed
- `/saboton spyenhancement removeimports` - remove tracked imported KoS players, preserving local memberships and suppressing removed names
- `/saboton spyenhancement cancel` - cancel queued/in-progress local sync work (already imported entries remain)
- `/saboton spyenhancement allowsync [player|guild] <name>` - allow a removed imported name to return on the next sync
- `/saboton spyenhancement status` - show Spy list counts, sync status, and Cyrillic cache counts
- `/saboton spyenhancement debug` - toggle session-only sync chat diagnostics (200-line limit per enable); shows identity/roster, send results, incoming frames, rejection reasons, and concurrent-start decisions. Enable on both clients before reproducing, then share the output. Status also includes send-call and received-frame counts. Diagnostics include character identities and guild scope, but not KoS target names or reason text.
- `/saboton spyenhancement detect [player|guild] <name>` - analyze one player or guild name
- `/saboton spyenhancement checkcyrillic` - show spelling clues from the current player target's name, available surname, and guild; suitable for a macro
- `/saboton spyenhancement detectkos` / `detectguilds` - scan Spy's KoS players and watched guilds for Cyrillic names
- `/saboton spyenhancement cyrillicstats` / `clearcyrillicache` - show or clear spelling-analysis cache (old-format results are discarded)
- `/saboton minimap` - toggle the minimap button's visibility; also available as a checkbox in Options
- `/saboton options` - open the shared settings panel

## Technical notes

- Lua 5.1-compatible WoW addon code
- `src\Core.lua` bootstraps the shared namespace, module registry, slash command dispatcher, and settings persistence.
- Each feature lives in its own file under `src\Modules\` and self-registers via `addon.RegisterModule(name, module)`; a module implements `OnEnable()` (called once on `ADDON_LOADED`) and `HandleCommand(message)`
- A module can optionally implement `GetOptionsSchema()` to appear in the settings panel; some modules also expose dedicated editor or dashboard methods.
- A schema may provide a `dashboard` with view/actions and suppressed-entry callbacks. Options renders the same controls in a canvas Settings category or fallback window, keeping widget code out of feature modules. Refresh runs once per second only while the dashboard is visible.
- Squeaky Toy uses the `UNIT_DIED` frame event (as of Patch 12.0.0/Midnight, addons can no longer register `COMBAT_LOG_EVENT_UNFILTERED`)
- Spy Enhancement requires Spy for KoS/watch-list access; Spy is an optional load-order dependency so the other modules work without it. Sync uses native messaging and timers, not an incidental Ace library installation.
- Forever's space-separated guild-message names are normalized to Spy's `First-Surname` identities for self-filtering and peer routing; surnames are never treated as internal realms.
- `src\Support\GuildSync.lua` handles bounded, paced guild exchanges with provider callbacks. Each frame is at most 255 bytes; native sends are spaced by at least 1.25 seconds, with server-result backoff. Records up to 8,192 bytes use acknowledged continuation chunks; requested records are streamed one at a time. Snapshots are limited to 500 players and 500 guilds. Large reconciliations, particularly with reasons, can take many minutes; restrictions and server throttles can extend that time.
- `src\Support\PartyCooldowns.lua` owns cooldown state, preset definitions, freshness, validation and wall-clock restoration without UI/network calls. `src\Support\CooldownSync.lua` owns the lightweight full-snapshot group protocol; it is separate from the acknowledged bulk guild-list transport because cooldown state must be regenerated rather than queued as immutable records. `src\Modules\PartyCooldownTracker.lua` connects these helpers to WoW APIs, shared options, timer rows and module persistence. `TimerBars.MakeMovable` accepts an optional separate drag handle.
- Discovery keeps up to 32 peers, coalesces repeated starts, and shares send opportunities with long transfers. Disconnected peers release their queues on roster updates, or after 3 minutes without progress if no disconnect event arrives. Local combat/chat pauses do not consume that timeout; a remotely restricted peer may need a later manual retry. Imported names survive interruption. This is best-effort per-peer reconciliation, not guaranteed all-to-all convergence in one guild-wide round.
- Combat and active chat lockdown still pause sync. Forever's broad outgoing-restriction flag is not used as a preflight veto: native send results determine whether submission is allowed, and peer acknowledgments determine success.
- Sync starts listening only after saved settings are restored. No network queue survives reload; imported-name suppression and confirmed-peer metadata do, subject to the SavedVariables limitation above. The [sync implementation notes](docs/GUILD_SYNC_IMPLEMENTATION.md) document the protocol, bounds, and remaining live checks.
- Squeaky Toy matches readable death GUIDs against group members and checks their class; the broader test triggers also scan target, focus, mouseover, nameplate, boss, and arena tokens.
- Extra Attack cannot use combat log events (addons can no longer register `COMBAT_LOG_EVENT_UNFILTERED`). Its previously tested `COMBAT_TEXT_UPDATE` fallback did not fire for real procs on the tested Forever client and has been removed.
- The legacy `PLAYER_SWING(swingDuration, swingType)` detector catches extra attacks such as Hand of Justice and Ironfoe: an extra attack lands as a main-hand swing far earlier than the current swing duration allows. A threshold under 50% of the expected interval excludes parry-haste false positives; swing duration is learned from the event itself so haste/Flurry are tracked without touching `UnitAttackSpeed` (secret in combat). Windfury Totem (each rank procs its own spell: 8516/10608/10610 for Ranks 1-3) and Windfury Weapon (rank spells 8232/8235/10486/16362 plus proc spell 439440) are detected separately from their `SPELL_UPDATE_COOLDOWN` events; Weapon counts as two hits. With the experimental option, off by default, Seal of Command proc spell 20424 cooldown updates count as one hit each; activation spell IDs are not counted.
- Gathering Timer reads loot slots on `LOOT_READY`/`LOOT_OPENED`. When a readable source GUID is available, non-`GameObject` sources are rejected; otherwise the item match is used. Reopening a node restarts the timer, so the final pick wins.
- Tank Target wraps every unit API in `pcall` and treats secret values as unreadable: it prefers nameplate-frame identity comparisons (no values read), falls back to GUIDs, and passes secret `UnitIsUnit` booleans to `SetAlphaFromBoolean` so visibility is decided by the game. Mark frames are version-tagged, parented to the plate (not `plate.UnitFrame`), and anchored to a visible health bar found by `src\Support\NameplateBars.lua` (known addon fields, then a depth-limited child scan for the widest visible StatusBar). Updates run on target/roster/nameplate events plus a 0.25 s ticker, since tanks swap targets faster than events alone capture. The shield uses the `groupfinder-icon-role-large-tank` atlas with role-icon fallbacks. The design follows ScryWoW's tank-target feature (see credit in the module).
- `src\Options.lua` builds native Settings controls from module schemas. Text options use `SabotonTextInputControlTemplate` in `src\Options.xml`; dedicated editors and the fallback panel use separate frames.

## Tests

Run all `tests/test_*.lua` files from the addon root with standard Lua 5.1 before a release, as in `.github/workflows/release.yml`. They use mocked WoW APIs and do not replace in-game testing. With Node.js available, an individual suite can also be run with `npx --yes --package fengari-node-cli fengari tests/test_wowhead_link.lua`; Fengari is not a substitute for Lua 5.1 validation. For example, Lua 5.1 rejected a UTF-8 byte-order mark that Fengari accepted.

GitHub Actions also runs the Lua 5.1 suites on branch pushes and pull requests, independently of release publishing.

The persistence integration suite loads Lua files in TOC order through `tests/addon_harness.lua`. It requires Lua file I/O, which the Fengari CLI does not provide. The harness checks that `src/Options.xml` exists but does not execute XML; client-side template loading still needs in-game validation. The party-cooldown module suite deliberately loads only its dependencies.

Party-cooldown tests cover state freshness at the exact 180-second boundary, unknown invalidation, unclamped reports, cast deduplication, restoration as estimates, strict payload validation, pacing/retries, sender/class checks, shared options/persistence, surname ambiguity, restrictions and drag handles. Run `tests/test_party_cooldowns.lua` and `tests/test_party_cooldown_module.lua` alongside the shared timer and persistence suites.

AutoGhetto tests simulate discovery, helper eligibility, invite matching, group verification, timeouts, cancellation and button visibility. Run `tests/test_autoghetto.lua` alongside the shared options and persistence suites; further in-game testing is needed.

The guild-sync tests simulate multiple clients, restrictions, lost data/ACKs, throttling, concurrent initiators, invalid records, and transfer limits. Run `tests/test_guild_sync.lua` for the transport, `tests/test_guild_sync_recovery.lua` for twenty-client bursts, disconnects/reconnects and exact idle-timeout boundaries, `tests/test_spy_enhancement.lua` for the Spy adapter, and `tests/test_spy_options.lua` for modern/fallback dashboard controls, alongside the persistence/core tests. Basic two-client transfers were confirmed in-game on beta.3; twenty-client load, Forever sender/receiver combat, roster behavior, and visual layout still require in-game validation before release.

The recovery tests verify bounded queue drainage and successful transfers under simulated conditions, not guaranteed all-to-all convergence or real server throughput.

Use the [live-testing checklist](docs/LIVE_TESTING.md) to record client and scenario details for the Forever-specific checks that mocks cannot verify.

## Releases

See the [changelog](CHANGELOG.md) for version history. Existing ZIPs are snapshots and do not change when source or documentation changes.

To create a ZIP locally on Windows for manual CurseForge upload, run from the addon root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\package-release.ps1
```

The script reads the TOC version and writes `releases\SabotonEssentials-<version>.zip`. The `releases` directory is ignored by Git. It packages the current working files, including uncommitted changes, and refuses to overwrite an existing ZIP. Run the tests and check the addon in-game before uploading. Verify the archive has the expected root folder, matching TOC version and listed files, required media, and linked documentation.

Releases use the [BigWigs WoW Packager](https://github.com/BigWigsMods/packager). It builds a ZIP containing the `SabotonEssentials` addon directory, detects Forever from interface `16001`, and generates release notes from Git history. Tests and original media sources are excluded from the ZIP.

1. Update `## Version` in `SabotonEssentials.toc` and the changelog, run the Lua 5.1 suite, and commit the changes.
2. Check the current tag, remote, workflow, and intended publishing destinations before creating and pushing an annotated tag matching the TOC version, for example `git tag -a v1.2.3 -m "Release 1.2.3"` followed by `git push origin v1.2.3`. Do not replace a pushed tag without explicit approval; use a new version when appropriate.
3. GitHub Actions runs the Lua tests, verifies the archive, and publishes it as a GitHub release and workflow artifact. Tags such as `v0.2.0-beta.1` or `v0.2.0-alpha.1` are marked as prereleases; the TOC version must match without the leading `v`. Check the workflow result and the published release and asset rather than assuming a tag push succeeded. When an asset is uploaded manually, compare its digest with the intended ZIP. The workflow's artifact upload must include hidden files because the package is built in `.release`.

For automatic CurseForge uploads, create the WoW addon project on CurseForge, add its numeric project ID as the GitHub Actions repository variable `CURSEFORGE_PROJECT_ID`, and add an [author API token](https://authors.curseforge.com/#/settings/api-tokens) as the repository secret `CF_API_TOKEN`. Both are required if either is configured. Without them the workflow still publishes the ZIP on GitHub, where it can be downloaded and uploaded manually. CurseForge processes and may review uploaded files before publication; check that it lists the intended Forever game version. Re-running a successful CurseForge upload can create a duplicate file.

The [CurseForge upload API](https://support.curseforge.com/en/support/solutions/articles/9000197321-curseforge-upload-api) is separate from the public CurseForge mod-distribution API. The packager assigns the release type from the tag and looks up the game version using the TOC interface number. Update the interface only after testing against the target client.

For project submission, CurseForge requests an English description, an appropriate license and categories, and an original square PNG logo of at least 400x400 pixels. Verify that all bundled media can be redistributed. CurseForge's WoW processor expects a ZIP with folders at its root and a case-matching `SabotonEssentials/SabotonEssentials.toc`. New projects need an approved release or beta file to sync to the CurseForge app. See the [submission guide](https://support.curseforge.com/support/solutions/articles/9000199552-project-submission-guide-and-tips), [file types](https://support.curseforge.com/support/solutions/articles/9000197242-file-project-types-and-additional-fields), and [WoW file processor rules](https://support.curseforge.com/support/solutions/articles/9000210425-curseforge-file-processor-errors-per-game).
