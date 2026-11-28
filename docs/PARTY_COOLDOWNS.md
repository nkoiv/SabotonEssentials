# Party Cooldowns (beta)

[Back to Saboton Essentials](../README.md)

An opt-in movable window for a curated catalogue of major group cooldowns in parties and raids up to 40 members. Enable it in Options or with `/saboton partycooldowns enable`. Ability visibility is grouped into **Utility**, **Defensive** and **Offensive**. On a fresh install only **Rebirth, Soulstone application and Innervate** are selected; the window itself remains off. Saved choices from earlier versions are preserved, including previously enabled abilities. All ability choices can be changed even while the window is hidden. In fallback Options, use the arrows to switch between General and the three ability groups.

The initial catalogue covers:

- **Utility:** Innervate, Rebirth, Soulstone application, Tranquility, Mana Tide Totem.
- **Defensive:** Lay on Hands, Shield Wall, Frenzied Regeneration, Barkskin, Last Stand, Blessing of Protection, Divine Shield, Deterrence, Vanish.
- **Offensive:** Recklessness, Power Infusion, Arcane Power, Adrenaline Rush, Bestial Wrath.

These are individual visibility choices, not group-wide switches. **Alt + left-drag** the header or any row to move the whole window out of combat, even when locked. Ordinary dragging still requires unlocking. Larger groups are paged in sets of 12 rows using the header's arrow buttons. These controls use the existing shared Options framework, including its fallback UI.

**Talent-only abilities** (Mana Tide Totem, Last Stand, Deterrence, Power Infusion, Arcane Power, Adrenaline Rush and Bestial Wrath) appear only after a local spellbook lookup, a player's ready/cooldown report, or a readable cast confirms that player has the ability. A restored running timer also counts as evidence. An unknown report alone is not confirmation; in particular, a remote player whose cooldown data is restricted may stay hidden until a usable report or cast is seen. Evidence remains for the current roster session even after readiness expires, but a report that the ability is not known removes it, as does leaving the roster or stopping tracking. A non-sharing player who respecs without a new report may remain visible until they leave; missed or restricted casts can leave a talented player hidden. Regular class abilities retain their existing visibility behavior.

**Two independent toggles:** **Show Party Cooldowns** is off by default; **Share my cooldowns with group members** is on by default. SabotonEssentials users report their cooldowns in the background without needing to see or enable the tracker window. Uncheck sharing (or use `sync off`) to disable all cooldown sending and receiving, regardless of the display setting. Reporting includes all presets of the player's class even when an ability's display checkbox is off. Members without sharing can only be estimated from readable group cast events; Forever may hide those events in combat, and range or missed events can prevent detection. No combat log is registered.

**Show tracker when** selects **Party or raid** (default), **Always**, or **Raid only**. This only filters the window when the display toggle is on; it does not change background tracking or sharing. Always permits solo display but does not force an empty locked window to appear. The local preview ignores this filter and the display toggle. Existing installations without this setting receive the Party or raid default; their display and sharing choices are unchanged. In fallback Options, click the setting to cycle through the modes.

**Hidden is not inactive:** with default settings, background tracking/messaging runs but no tracker window is created. Turning the display off hides the window without clearing cooldowns or interrupting sharing. With **both display and sharing off**, there are no active tracking events, polling timer or game-state queries, and runtime records/queues are cleared. An explicitly requested `test` preview never transmits simulated data or changes either toggle; if both toggles are off, its local display timer stops when the preview closes. Previously saved sharing-off choices remain respected.

Both configuration UIs include **Show / hide preview**; position locking, width and row height remain configurable while tracking is disabled. The unlocked header is blue and marked "drag"; it and all rows stay inside the clamped window. Fallback configuration is also movable by its title area. Row status has a reserved right-aligned column so long character/spell names cannot cover countdowns. When space is tight, names are shortened to a surname initial, then to the first name or less, prioritizing the ability. Hover for the full name and ability; widen the window if an ability name itself is too long to fit. Empty unlocked windows explain why no rows match. Paging buttons disable at the first/last page.

- **Reported ready** (green): a recent readable cooldown query from your client or a group member's client. It is a last-observed state, not a guarantee that the spell remains usable.
- **Countdown** (blue): a recent readable cooldown report. The sender's actual remaining time and duration are preserved rather than clamped to your base-cooldown preset.
- **`~` countdown** (amber): a base-duration cast estimate, restored timer, or report at least 180 seconds old.
- **Unknown** (gray): no usable current readiness evidence, an explicit unknown report, or a countdown that expired. Expiry never automatically becomes Ready. Ready/known-spell reports expire after 180 seconds, and entering combat or a messaging restriction clears earlier remote-ready claims.
- **Offline / Dead**: readable roster availability overrides the row label. A recent report that the player does not know an ability hides that row until the report expires.

**Soulstone application is not resurrection availability.** A Warlock's row tracks the cooldown for applying a Soulstone item, not whether an applied Soulstone remains on a target or can still resurrect them. `Stone ready` means a readable ready item was found in the Warlock's bags; it does not mean someone is soulstoned. If no stone is present or item cooldown data is inaccessible, the state is unknown unless a recent readable application cast supplies an estimated cooldown. A consumed item does not make the cooldown ready. Item-use/cooldown APIs and cast visibility require live Forever testing.

**Active effects in the same bar:** Abilities with configured effect durations show `Active 8s` (or `~Active 8s` for an estimate) above the remaining cooldown, such as `CD 3:56`. While active, the bar fill counts down the effect rather than the cooldown. Whenever the tracker contains an ability with an effect timer, rows are always at least 32 pixels tall to fit both lines without shifting when effects start or end. Once the effect ends, the bar resumes its cooldown fill without resetting that cooldown. Shield Wall and other self-buffs use readable self-aura duration/expiration reports when available; targeted and pet effects use cast estimates, which may end early. Shield Wall's Forever base cast estimate is 12 seconds with a 15-minute untalented cooldown. Readable cooldown reports preserve the protection-talented 4-minute cooldown; cast-only estimates do not assume talents. Restricted or missing in-combat aura data downgrades known active timing to an estimate rather than canceling it. Early self-buff removal is confirmed only when the local aura lookup returns readable absence out of combat. Short-lived effect state is not restored after reload. Abilities without a configured effect duration show cooldowns only.

Base presets checked against Wowhead's **Forever** tooltip data (2026-11-28), including every listed rank:

| Ability | Base cooldown | Active duration | Minimum level |
| --- | --- | --- | --- |
| [Innervate](https://nether.wowhead.com/forever/tooltip/spell/29166) | 6 minutes | 20 seconds | 40 |
| [Rebirth](https://nether.wowhead.com/forever/tooltip/spell/20484) | 30 minutes | Instant resurrection | 20 |
| [Lay on Hands](https://nether.wowhead.com/forever/tooltip/spell/633) | 20 minutes | Instant heal | 10 |
| [Shield Wall](https://nether.wowhead.com/forever/tooltip/spell/871) | 15 minutes | 12 seconds | 28 |

[Improved Shield Wall](https://nether.wowhead.com/forever/tooltip/spell/12312) reduces its cooldown by 11 minutes to 4 minutes. These are fallback estimates only; readable client reports take precedence. Wowhead data is not a substitute for live Forever beta validation.

Additional Forever base estimates: [Soulstone item](https://nether.wowhead.com/forever/tooltip/item/5232) 30 min; [Tranquility](https://nether.wowhead.com/forever/tooltip/spell/740) 5 min; [Mana Tide Totem](https://nether.wowhead.com/forever/tooltip/spell/16190) 5 min; [Frenzied Regeneration](https://nether.wowhead.com/forever/tooltip/spell/22842) 3 min / 10 sec; [Barkskin](https://nether.wowhead.com/forever/tooltip/spell/22812) 1 min / 15 sec; [Last Stand](https://nether.wowhead.com/forever/tooltip/spell/12975) 3 min / 20 sec; [Blessing of Protection](https://nether.wowhead.com/forever/tooltip/spell/1022) 5 min; [Divine Shield](https://nether.wowhead.com/forever/tooltip/spell/642) 5 min / 10 sec; [Deterrence](https://nether.wowhead.com/forever/tooltip/spell/19263) 5 min / 10 sec; [Vanish](https://nether.wowhead.com/forever/tooltip/spell/1856) 5 min; [Recklessness](https://nether.wowhead.com/forever/tooltip/spell/1719) 30 min / 15 sec; [Power Infusion](https://nether.wowhead.com/forever/tooltip/spell/10060) 3 min / 15 sec; [Arcane Power](https://nether.wowhead.com/forever/tooltip/spell/12042) 3 min / 15 sec; [Adrenaline Rush](https://nether.wowhead.com/forever/tooltip/spell/13750) 5 min / 15 sec; [Bestial Wrath](https://nether.wowhead.com/forever/tooltip/spell/19574) 2 min / 18 sec.

Hover a row for its source and observation age. Readable own cooldowns are polled every 0.5 seconds, respecting cooldown rate and ignoring GCD-only results. A short cast grace period handles delayed cooldown updates; restricted reads preserve active countdowns. The first beta uses base-duration estimates for observed casts, not talent-adjusted guesses.

The module sends full class snapshots on the `SECD1` prefix to PARTY, RAID or INSTANCE_CHAT, on state changes, every 60 seconds, and after a group-state request. Native sends are paced at least 1.25 seconds apart; blocked/throttled submissions retry after 5 seconds with remaining time recomputed. Incoming reports must resolve to an unambiguous current group member and match that member's class. Payloads are bounded to 255 bytes and validated atomically. Submission success does not confirm delivery. Chat restrictions may block live combat tracking even when everyone has the module; broad outgoing-restriction flags are not used as a veto. This protocol does not interoperate with standalone ForeverCDs.

Prefix registration accepts both the current numeric success/already-registered results and the older boolean success result. A genuine registration failure prevents sharing until registration succeeds; check `/saboton partycooldowns status` and reload after resolving the failure.

Running timers are saved on observed casts, received snapshots, own-state changes and logout, then restored using wall-clock expiry **as estimates**. Settings use the normal module persistence hooks; unchanged polling does not repeatedly serialize other modules. Forever may not load SavedVariables after relog; this module cannot guarantee persistence and does not add a macro mirror. Preview/debug state and network queues are session-only.

Snapshots carrying active-effect evidence use `S|2|` with optional effect kind/remaining/duration fields; cooldown-only `S|1|` reports remain accepted. Each complete class snapshot is bounded to 255 bytes; worst-case lengths for every catalogue class are tested. Earlier beta clients do not recognize the expanded spell IDs and can reject a whole new snapshot, so update all group clients when testing sharing. This is not a custom-spell or cross-version catalogue synchronization protocol.

## Commands

- `/saboton partycooldowns enable|disable` - show/hide the tracker window without changing sharing.
- `/saboton partycooldowns status` - show tracked states, fresh reporting peers, restrictions and event/message counters.
- `/saboton partycooldowns options` - open the module's Settings category or its schema-driven fallback window.
- `/saboton partycooldowns sync on|off|status` - configure/report group sharing; off also stops receiving reports.
- `/saboton partycooldowns lock|unlock` - lock/unlock the drag header.
- `/saboton partycooldowns resetposition` - return the window to its default position out of combat, preserving other settings.
- `/saboton partycooldowns test` - toggle simulated ready, reported, estimated and unknown rows. Simulated data is never transmitted; normal reporting continues if sharing is on.
- `/saboton partycooldowns debug` - toggle session-only diagnostics, capped at 120 lines. Output includes preset cooldown state and send results, not raw restricted event values.

**Beta checks:** with two updated clients, verify out-of-combat and in-combat casts, Soulstone application and item consumption, Shield Wall's active duration (including talents and early cancellation), Innervate cast estimates, boss/chat restrictions and delayed recovery, a member without the module, range, party/raid transitions, surnames, death/disconnects, and reload/full relog during a countdown. Verify a secret own cooldown never becomes a fabricated ready report. General aura/meter inference, custom spells, alerts and unit-frame attachments are not implemented. Offline mocks do not verify current Forever API behavior or UI layout.

Credit to **42nd Design LLC** and [ForeverCDs](https://www.curseforge.com/wow/addons/forevercds) ([source](https://github.com/42ndDesign/ForeverCDs)) for the group-cooldown idea and hybrid detection logic. The SabotonEssentials module is independently implemented rather than copied from the addon.
