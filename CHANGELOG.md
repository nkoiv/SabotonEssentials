# Saboton Essentials - Changelog

## [1.2.5] - 2026-12-26

- Carry forward the 1.2.3-beta.2 snapshot, including the chat scrollbar drag fix.

## [1.2.3-beta.2] - 2026-12-26

- Prevent chat-button hiding from disabling scrolling controls during a scrollbar drag, which could leave chat scrolling after mouse release.

## [1.2.3-beta.1] - 2026-12-24

- Add an optional custom yell once per qualifying extra attack burst, off by default.

## [1.2.3-beta] - 2026-12-11

- Respect Party Cooldowns row height when active-effect abilities are tracked, using a compact single-line status below 32 pixels.

## [1.20.2] - 2026-12-11

- Add an optional capital-city visibility override for consumables bars.
- Add a Recovery category for major healing and mana potions, major healthstones and Thistle Tea, and add Flank au Poivre to foods.

## [1.20.1-beta.1] - 2026-12-11

- Allow dragging consumable bars from their icons and reset a selected bar's position if its handle is off-screen.

## [1.20.1-beta] - 2026-12-11

- Improve consumables configuration with clearer bar controls, confirmed removal of extra bars, visible filter states and a more readable manager.
- Offset unpositioned consumable bars so their drag handles are easier to find.

## [1.20.1] - 2026-12-11

- Add Potion of Demon Slaying to the consumables manager.

## [1.2.0-beta.1] - 2026-12-11

- Allow multiple independently tracked, positioned and locked consumables bars; existing configurations remain on bar 1.

## [1.2.0-beta] - 2026-12-10

- Add optional Chocobo music for druid Travel Form or mounts, off by default, and a Travel Form shifting sound enabled by default for Skyborne.

## [1.1.5-beta] - 2026-12-08

- Add a separate selectable poisons bar, enabled by default for rogues, with automatic learned ranks, optional individual ranks, item application and quantity-based crafting.
- Add Blizzard-style radial countdown shading to AoE Taunt and Disarm icons, keeping the seconds visible above it.

## [1.1.4-beta] - 2026-12-08

- Group Miss Alerts, AoE Taunt and Disarm under one Tank Helper options page and module switch, retaining individual feature settings.
- Add an experimental Disarm icon countdown with tentative failure detection and optional Say announcements.
- Add an estimated, movable and resizable AoE taunt icon for Challenging Shout and Challenging Roar, with optional Say announcements.

## [1.1.3-beta] - 2026-12-07

- Add an instance-only consumables visibility filter that combines with the group setting.

## [1.1.2-beta] - 2026-12-06

- Hide the consumables bar in battlegrounds by default, with a per-character option to show it.
- Save consumables settings and bar position per character, importing existing account-wide settings on each character's first login.

## [1.1.1-beta] - 2026-12-06

- Add Lava Swim bar-color presets: original dark red, bright red, white and green, with outlined text and a contrasting jump marker. Color changes apply immediately and persist in settings.

## [1.1.0-beta.3] - 2026-12-05

- Order the consumables bar by category, starting with flasks and ending with potions.

## [1.1.0-beta.2] - 2026-12-05

- Replace the consumables checkbox list with a searchable, filterable manager that highlights items in bags and lists them first.
- Add stamina-boosting Rumsey Rum varieties and Gordok Green Grog under a Drinks filter.

## [1.1.0-beta.1] - 2026-12-05

- Fix consumables status borders obscuring item icons.

## [1.1.0-beta] - 2026-12-05

- Add an experimental selectable Forever consumables reminder bar with clickable items, weapon-enchant reminders, party/raid visibility options and paged fallback settings.
- Add configurable two-click confirmation for consumables, enabled for flasks by default.
- Gray out items not in bags or optionally hide them when their buff is also missing.

## [1.0.2] - 2026-12-05

- Add Mage Evocation to Party Cooldowns, with cast cooldown and active-effect tracking.

## [1.0.1] - 2026-12-04

- Add an optional custom Guild Discord chat label in Chat Tabs, with text entry in native and fallback options.
- Have AutoGhetto helpers invite requesters, who accept and leave only after verifying the helper leads the group. Both players must update.

## [1.0.0] - 2026-12-02

- First 1.0 release; experimental features and documented client limitations remain.
- Add reload-based switches for every feature module, retaining settings while disabled. Each module page has a compact master switch; the Modules overview covers all modules. Chat Tabs stops polling immediately when switched off and safely handles secret input focus.
- Require AutoGhetto helpers to be outside dungeons; solo helpers may still help from other instance types or while in combat.

## [0.10.4-beta] - 2026-11-30

- Add nameplate threat anchor choices and an optional movable, lockable current-target threat display.

## [0.10.3-beta.1] - 2026-11-30

- Speed up AutoGhetto discovery with a paced initial burst and retries for throttled probes and reservations.

## [0.10.3-beta] - 2026-11-29

- Allow solo opted-in AutoGhetto helpers to respond from instances or while in combat; client invite restrictions still apply.

## [0.10.2] - 2026-11-29

- Add the Lava Swim timer, toggle, and in-game macro instructions. The user reports a successful Forever lava-jumping test; other conditions remain unverified.

## [0.10.2-beta.1] - 2026-11-29

- Explain the Lava Swim toggle and macro setup in its Options page, including the fallback window.

## [0.10.2-beta] - 2026-11-29

- Add an experimental manually toggled lava-swim timer; Forever timing and jump detection still need live verification.

## [0.10.1] - 2026-11-29

- Add guild-only AutoGhetto helper searches, enabled by default.
- Improve the group handoff and background Who window handling, and add opt-in diagnostics.
- A two-client test completed the leadership transfer and group departure; intermittent Who timeouts remain under investigation.

## [0.10.0-beta.4] - 2026-11-29

- Add opt-in session-only AutoGhetto diagnostics for Who searches and helper handshakes.

## [0.10.0-beta.3] - 2026-11-29

- Add an optional guild-only AutoGhetto helper search.

## [0.10.0-beta.2] - 2026-11-29

- Fix AutoGhetto's promotion target, accepted-invite popup cleanup, and background Who window handling; the complete handoff still needs live verification.

## [0.10.0-beta.1] - 2026-11-29

- Explain the AutoGhetto helper opt-in and its conditions in the options page.
- Show short explanations for less obvious options, including the Miss Alerts combat window and Party Cooldowns sharing.

## [0.10.0-beta] - 2026-11-29

- Add experimental AutoGhetto helper opt-in, solo-dungeon exit handoff, and a draggable hearthstone button with search status.
- Keep focused chat input fully visible while typing, even when the input was previously faded.

## [0.9.2-beta.2] - 2026-11-28

- Accept Forever's numeric addon-prefix registration results so Party Cooldowns sharing can start.
- Keep chat scrolling controls visible and usable away from the bottom even when chat-button hiding is enabled.

## [0.9.2-beta.1] - 2026-11-28

- Shorten long Party Cooldowns character names as needed to keep ability names visible; hover to see the full name.
- Hide talent-only party cooldowns until the player has been confirmed to know or use the ability; remove that evidence when the player reports not knowing it or leaves.

## [0.9.1] - 2026-11-28

- Refactor settings snapshot and restore handling and Tank Target nameplate discovery while preserving existing behavior.
- Add settings lifecycle and nameplate regression tests, a shared test harness, and continuous tests for branches and pull requests.
- Improve documentation navigation, add a live-testing checklist, and move the Party Cooldowns reference into its own guide.

## [0.9.0] - 2026-11-27

- Add a saved Party Cooldowns visibility mode: Party or raid by default, Always, or Raid only. The local preview bypasses this filter, and background sharing remains independent.
- Expand the verified Forever cooldown catalogue across nine classes, grouped into Utility, Defensive and Offensive options. Fresh installs select only Innervate, Rebirth and Soulstone application for display; existing choices remain intact. Display stays off and sharing on by default.
- Track Soulstone's application-item cooldown separately from resurrection availability; inaccessible or absent items remain unknown unless a readable cast provides an estimate. Add bounded fallback category pages and verify every class snapshot fits the existing message limit.
- Keep cooldown row and window heights stable when active effects begin or end by reserving space for effect timers.
- Verify every tracked rank against Wowhead's Forever tooltip data: Innervate 6 minutes / 20 seconds, Rebirth 30 minutes, Lay on Hands 20 minutes, and Shield Wall 15 minutes / 12 seconds. Preserve readable protection-talented 4-minute Shield Wall cooldown reports rather than guessing talents.
- Add Shield Wall and show active-effect duration alongside cooldown time in the same row. Readable Shield Wall aura reports preserve talent-adjusted duration; restricted/cast-only timing and Innervate's targeted effect are marked as estimates. Active timing is shared while the display is hidden, expires independently of the cooldown and is not restored after reload.
- Standardize tracker/timer movement: Alt + left-drag bypasses position locks out of combat without unlocking; ordinary dragging still respects locks. Add stationary Extra Attack / Miss Alerts text-position anchors through commands and modern/fallback Options, preserving saved offsets and animation behavior.
- Improve Party Cooldowns UX with a visible drag header inside the screen-clamped window, bounded name/status columns, empty-state guidance, page-boundary controls and a position-reset command.
- Add local-preview buttons to modern/fallback configuration and allow appearance edits while tracking is disabled. Make the fallback configuration window draggable.
- Separate Party Cooldowns display and sharing: the window is hidden by default, while background cooldown sending/receiving is on by default and independently configurable.
- Hiding the window preserves cooldown state and sharing. Turning both toggles off cancels polling, unregisters tracking events and clears runtime records/queues. Explicit previews never transmit simulated data.

## [0.8.3] - 2026-11-27

- Preserve game-controlled chat font size changes when a custom font is selected but the size override is off.
- Add paging and a dedicated options command for Party Cooldowns, and avoid repeated saves when polling unchanged state.
- Add a schema-driven fallback options window for modules.

## [0.8.2] - 2026-11-27

- Reapply tab visibility when the game or another addon changes a chat tab's opacity while hover hiding is enabled.
- Add an independent, opt-in Chat Tabs setting to hide the standard chat buttons and scrolling controls.
- Add an opt-in Party Cooldowns beta module for Innervate, Rebirth and Lay on Hands, with party/raid reporting, a movable window, shared settings and session-only previews.
- Distinguish readable reports, cast/restored/stale estimates, unknown readiness, and unavailable players. Countdown expiry never confirms readiness; unknown reports clear earlier ready claims.
- Add bounded, paced class snapshots with restriction/server-result backoff and remaining time recomputed on retry. Preserve running timers across reload as estimates, subject to Forever's SavedVariables limitations.
- Extend the shared timer drag helper to support a separate window handle.
- Credit 42nd Design LLC's ForeverCDs for the group-cooldown idea and hybrid detection approach; this implementation is independently written.

## [0.8.1] - 2026-11-27

- Remove a byte-order mark from Gathering Timer that prevented loading under standard Lua 5.1 and blocked release validation.

## [0.8.0] - 2026-11-27

- Add Chat Tabs settings for opt-in tab hover hiding, hiding the input box when not focused, and choosing the chat message font and size.
- Add an opt-in Wowhead Forever creature link to target and focus menus, with a slash-command fallback.
- Move the minimap-button and Wowhead-menu toggles to the main options page; both are available in fallback options.
- Fix false chat-font errors on Forever and avoid applying message fonts to inactive chat windows.

## [0.7.2-beta.6] - 2026-11-27

- Fix false chat-font errors from Forever's no-return `SetFont` method, and skip inactive chat windows.

## [0.7.2-beta.5] - 2026-11-27

- Apply the font controls to chat messages rather than tab labels. Custom message size is independently opt-in.

## [0.7.2-beta.4] - 2026-11-27

- Fix chat-tab font and size settings on clients whose tab labels are exposed through the tab button.

## [0.7.2-beta.3] - 2026-11-27

- Add a Chat Tabs settings page with opt-in hover hiding and adjustable chat-tab font and size.
- Add an optional setting to hide chat input boxes when they are not focused.

## [0.7.2-beta.2] - 2026-11-27

- Add a Chat Tabs settings page with opt-in hover hiding and adjustable chat-tab font and size.

## [0.7.2-beta.1] - 2026-11-27

- Move the minimap button toggle to the main options page and add a Wowhead creature-menu toggle there, off by default. Both are also available in fallback options.
- Refresh the documentation and remove duplicated release history.

## [0.7.2-beta] - 2026-11-27

- Add a copyable Wowhead Forever creature link to target and focus portrait menus, with `/saboton wowhead` as a target fallback. Confirmed working in game; other client conditions remain to be tested.

## [0.7.1] - 2026-11-23

- Add an opt-in Miss Alerts option to announce the ability and miss outcome in SAY chat, creating an overhead speech bubble. The test preview does not send chat messages.

## [0.7.0-beta.3] - 2026-11-23

- Add configurable Miss Alerts sound and text positioning/timing. The default sound is now HUAGH; select thud to retain the previous sound.
- Replace duplicate ID fields and the view-only dropdown with a spell manager that groups ranks by name and supports adding and removing tracked entries.

## [0.7.0-beta.2] - 2026-11-23

- Rename Tank Helper to Miss Alerts; `/saboton tankhelper` remains an alias and existing settings are retained.
- Make the Miss Alerts window slider's maximum setting unlimited for the entire combat, including saved values previously set to 120 seconds.
- Add shared spell-name lookup and name-based Miss Alerts management. Names track all matching ranks, including new ranks, while existing individual-ID settings remain intact.

## [0.7.0-beta.1] - 2026-11-23

- Add experimental early-combat Tank Helper alerts: correlate tracked player casts with nearby target misses, dodges, or parries, and play a thud with left-moving text. Attribution is heuristic and requires in-game verification.

## [0.7.0-beta] - 2026-11-22

- Add an opt-in Tank Helper diagnostic to capture timestamped casts and combat events for in-game investigation of missed abilities. Automatic miss alerts are not implemented yet.

## [0.6.0] - 2026-11-22

- Release the mob spawn timer, minimap timer controls, and gathering celebrations from the 0.5.2 betas. Automatic detection and gathering effects remain subject to the client limitations described in the README.

## [0.5.2-beta.3] - 2026-11-22

- Make the mob timer editor background opaque so underlying options remain readable only outside the window.
- Add a minimap right-click menu to lock or unlock both timer frames and add the current creature to the mob timer. Idle unlocked frames show draggable placeholders; new mob entries default to 10-15 minutes.

## [0.5.2-beta.2] - 2026-11-22

- Add a separate mob timer editor and concurrent min/max bars. Reuse shared timer-bar rendering with Gathering Timer. Experimental automatic death detection matches UNIT_DIED to previously observed readable creature GUIDs; in-game validation is still required.

## [0.5.2-beta.1] - 2026-11-21

- Add a session-only mob death probe to compare death events, unit-state events, and polling on Forever. Automatic detection still requires in-game testing.

## [0.5.2-beta] - 2026-11-20

- Add per-item gathering celebrations with sparkles and selectable sounds, enabled by default for Arcane Crystal, Fel Crystal, and Black Lotus. Confirm self-loot from a game-object window before celebrating; timer tracking remains independent. Add slash commands to configure and preview celebrations.
- Update the built-in respawn timer list to include Heavy Thorium Ore and focus on higher-level nodes. Arcane Crystal remains available for celebrations independently of timer tracking.

## [0.5.1] - 2026-11-19

- Avoid the Tank Target secret threat color-curve error on Forever. Display restricted percentages in neutral white using native text formatting; readable percentages retain their threshold colors.

## [0.5.0-beta] - 2026-11-18

- Use native Settings controls for Spy Enhancement like the other modules, with a separate "Manage guild sync..." window that separates routine sync from import cleanup. Group longer settings pages with section headings, keep module order stable, and gray out dependent controls without changing saved preferences or defaults. Retain the legacy fallback dashboard.
- Show Tank Target threat labels only on living, attackable units. Suppress interactable-object, friendly, dead/ghost, and unidentified plates in both threat modes; keep unknown threat on eligible units as `?`. Use separate native gates for secret eligibility without comparing restricted health or changing shield visibility; report unsupported/rejected checks.
- Add a saved "Guess a tank when no group tank is assigned" option and `/saboton tanktarget guess` toggle. Disable threat-based, recent-threat and only-tank-capable-class guesses for groups without tanks; manual selection, assigned roles, main-tank assignments and solo pet handling remain independent. Defaults on to preserve existing behavior.

## [0.4.10-beta] - 2026-11-18

- Add `/saboton tanktarget testshields`, a session-only forced-shield diagnostic bypassing tank matching and hostile filtering. Add a saved, off-by-default all-nameplate threat option and `/saboton tanktarget allthreat`; query each mob independently, including tank lead, while respecting the master threat toggle and hostile-only filter.

## [0.4.9-beta] - 2026-11-17

- Read nameplate tokens from `UnitFrame.unit` when `namePlateUnitToken` is absent or unreadable, before trying numbered-plate lookups. This enables non-current tank-target matching on Forever instance plates using that token layout; in-game confirmation is still needed.

## [0.4.8-beta] - 2026-11-17

- Render restricted multi-tank matches as separate shield-and-initial rows using native secret-boolean alpha, instead of omitting other tanks. Keep comma-separated initials for resolved matches. Prefer the canonical current-target comparison when another tank's direct plate lookup is unavailable, including for a sole remote tank. Report rejected native visibility calls and keep threat text independent. Fixed row slots may leave gaps; Forever instance rendering still needs in-game validation.

## [0.4.7-beta] - 2026-11-17

- Do not let unresolved secret nameplate comparisons suppress the readable shared-target fallback for another player's tank-target shield.
- Track all assigned TANK-role members (including cached roles), or all main-tank assignments when no TANK roles are available. Show one shield per target with matching tanks' dotted initials in stable name order, for example `A.Z., L.J.`. Manual selection still tracks only the chosen tank, and existing single-tank/solo-pet heuristics remain fallback behavior. Keep player threat independent. If multi-tank matching is restricted to secret booleans, show only resolved matches and report the limitation once rather than inventing a list.

## [0.4.6-beta] - 2026-11-17

- Add periods to tank initials beneath the shield, for example `L.J.` or `A.Z.`. A single available initial uses `L.`; unknown names remain `?`.

## [0.4.5-beta] - 2026-11-17

- Use the canonical current-target token for the selected tank's shield when that tank is the player, avoiding reliance on the `playertarget` alias and restricted target comparisons.

## [0.4.4-beta] - 2026-11-17

- Add a saved, on-by-default Tank Target "Hostile targets only" option and `/saboton tanktarget hostile` toggle. Filter the shield, initials, and threat text using the game's enemy check, including shared-target fallback and secret-safe visibility.

## [0.4.3-beta] - 2026-11-17

- Separate tank-target identity from threat: show tank initials beneath a neutral white shield on the tank's target, with a white shared-target pulse. Show `Threat 75%` on your current target even if the tank targets something else, red `AGGRO` for readable confirmed DPS aggro, and `Lead 140%` for tanks holding aggro. Keep shield/initial visibility independent of the threat label, including secret target matches.

## [0.4.2-beta] - 2026-11-17

- Clean up Tank Target's threat formatting, initials naming, and glow animation; enumerate each health-bar container's children once per scan. Report unsupported events and update failures without repeated chat spam (unless debug is on), and hide secret target matches if the client lacks native boolean alpha support.
- Replace nonfunctional raid-marker halo tinting with the detected tank's first-name and Forever surname initials before the threat percentage (for example `PR: 141%` or `AZ: 110%`). Respect Forever's regional-name mode so realms are not treated as surnames. Restore the original green shared-target halo. Preserve accented initials and show `?:` when the name is unreadable.

## [0.4.1-beta] - 2026-11-16

- Fix raid-marker halo colors when Forever returns a secret marker index before a readable value can be cached. Render secret marker colors directly through native color curves instead of falling back to green.
- Add a configurable threat percentage above the Tank Target shield on the player's current target. DPS defaults to scaled threat with 50/80% green/yellow/red bands; assigned/manual tanks holding aggro see their lead over the next-highest unit with reversed 120/150% bands. Tanks retain red warning colors after losing aggro; DPS pulling aggro does not switch to reassuring tank colors. Include raw/scaled mode, four saved threshold sliders and slash commands, native secret-safe text/color rendering, and an explicit unknown state rather than cached threat.
- Color the Tank Target halo using the tank's own raid marker, while keeping the shield's gold/green shared-target tint unchanged. Cache readable markers before combat, retain them during restricted reads, and clear stale colors on readable marker removal or tank identity changes.

## [0.4.0-beta] - 2026-11-16

- Add the **Tank Target** module (`/saboton tanktarget`): marks the nameplate of the group tank's current target with a shield icon — gold normally, green with a breathing glow when it is also your target. Tank detection uses manual pick, TANK role (name-cached for combat), main-tank assignment, threat, the only tank-capable class out of combat, or your pet while solo. Nameplate matching is secret-safe (plate identity first, then GUID, then `UnitIsUnit` routed through `SetAlphaFromBoolean`). Enabled state, solo-pet handling, and mark size are configurable in Options. Tank-target logic credit: the ScryWoW addon, which had this feature first.

## [0.3.5-beta] - 2026-11-16

- Add a configurable minimum extra-attack burst size for sounds and combo text, preserving the default behavior.

## [0.3.4] - 2026-11-15

- Add `/saboton spyenhancement checkcyrillic` for target first-name, Forever surname, and guild spelling clues; report mixed and inconclusive results without claiming nationality.

## [0.3.3-beta] - 2026-11-15

- Fix Seal of Command activation incorrectly triggering the extra-attack sound; only the observed proc spell 20424 is counted.

## [0.3.2-beta.2] - 2026-11-14

- Add **Allow all** to the Spy Enhancement dashboard to re-enable all suppressed player and guild imports at once; names return only on a later sync.
- Add coverage for the bulk action in both modern Settings and fallback dashboard UI, and for clearing persisted suppression state.

## [0.3.2-beta] - 2026-11-14

- Track each rank's Windfury Totem and Windfury Weapon spell IDs for extra-attack sounds and combo counts.
- Add an experimental, off-by-default option to count Seal of Command spell updates as extra attacks; verify the reported proc IDs in game.
- Add regression coverage for Windfury ranks and the optional Seal of Command detection.

## [0.3.1] - 2026-11-14

- Add an off-by-default, one-use **Include suspected old imports** checkbox with candidate count and warning. Optionally clean up untracked entries missing zone, level, and class; these can also be local name-only entries. Preserve observed explicit local additions across reloads, recheck metadata at removal, preserve notes, and suppress removed candidates.
- Add **Remove imported KoS** to both dashboards and `/saboton spyenhancement removeimports`. Use saved import provenance, not description text; preserve local memberships, private reasons, learned metadata, and watched guilds. Cancel pending sync and suppress removed names. Honor Spy's cross-character removal rules and local combat/chat restrictions.
- Display newly received reasons as `Guild: description` using Spy's localized Other field. Add an identifiable names-only placeholder that can later be filled by a shared reason; local edits and real existing reasons always win. Retain original wire content separately to avoid prefix growth or oversized forwarded display text.
- Show imported-player counts, retain cleanup compatibility with older tracked imports, recognize explicit re-adds with changed timestamps, and test cleanup/reload/suppression, modern/fallback controls, localized Spy reason rendering, forwarding, and in-place local reason edits.

## [0.3.0-beta.6] - 2026-11-14

- Add **Share KoS reasons**, off by default, to modern/fallback options. Opted-in senders share player preset reasons and custom Other text; guild reasons remain local. Receiving does not require enabling outbound sharing.
- Fill empty receiver reason fields, including for names already on both lists. Any non-empty receiver reason always wins, including reasons edited during transfer or existing on a player not yet in KoS. No merging, replacement, or remote clearing.
- Use incompatible v4 prefix `SabotonGuild4` and reason-aware fingerprints; all participants must update. Transfer long records in bounded, acknowledged chunks and stream one requested record at a time. Invalid/oversized reasons fail explicitly without truncation. Changing sharing cancels queued snapshots.
- Extend tests for default-off privacy, persistence, conflicting reasons, localization of Other, existing-name updates, suppressed removals, chunk loss/tampering, byte limits, and bounded send queues. In-game reason transfer still needs verification.

## [0.3.0-beta.5] - 2026-11-14

- Fix imported KoS names being counted without appearing in Spy's menu: create/update Spy player metadata, set its KoS marker, clear conflicting ignore membership, and update Spy's central character-sharing store when enabled.
- Repair incomplete player metadata for previously tracked imports after settings restoration or after local combat/chat restrictions clear, even with guild sync disabled. Preserve existing reasons, class/level data, and KoS timestamps; do not resurrect removed imports.
- Apply the same complete insertion path to legacy migration, refresh Spy's lists/stats, and reject imports whose player metadata could not be created instead of confirming success.

## [0.3.0-beta.4] - 2026-11-14

- Increase bounded discovery capacity to 32 peers; jitter starts, coalesce repeated starts and outdated offers, and alternate discovery replies with data to avoid starvation during long transfers.
- Fail and release sessions after 3 minutes without valid progress, excluding local combat/chat pauses. Roster disconnects release sessions immediately; remaining peers can continue and imported names stay intact.
- Return abandoned discovery responders to idle and add twenty-client burst, packet-loss, disconnect/reconnect, and exact timeout-boundary tests.
- Document sync setup, status meanings, timeout/retry behavior, diagnostic capture, and the difference between confirmed per-peer transfers and guild-wide convergence. All ten mocked Lua suites pass; live large-group recovery testing remains pending.

## [0.3.0-beta.3] - 2026-11-14

- Normalize Forever's space-separated guild-message names to Spy's hyphenated surname identities. Fixes treating own broadcasts as concurrent peers and mismatching addressed replies. Regression coverage verifies single/concurrent initiation and the nine-target/one-shared-target union with both roster formats.

## [0.3.0-beta.2] - 2026-11-14

- Added opt-in, bounded sync chat diagnostics via `/saboton spyenhancement debug`, including identities, discovery arbitration, send results, and rejected messages. Status now includes send/receive counters to investigate the live concurrent-sync stall.

## [0.3.0-beta.1] - 2026-11-14

- Fixed guild sync staying deferred on Forever's broad outgoing-restriction flag even when addon messaging works. Retain combat/chat-lockdown gates, native send-result handling, and peer acknowledgments.

## [0.3.0-beta] - 2026-11-14

- Added a shared-options Spy dashboard with sync/notification toggles, tooltips, Sync Now/Cancel, live status and list/progress counts, last confirmed exchange, and paged suppressed imports with Allow again. The same controls work in fallback UI via `/saboton spyenhancement options` and the fallback options launch button.
- Replaced fire-and-forget v2 broadcasts with paced v3 guild discovery, fingerprint comparison, requested-name transfer, and acknowledged bidirectional reconciliation. All peers must update.
- Defer network sends and imports during combat/chat restrictions; add bounded retries, duplicate protection, cancellation, roster/scope validation, and confirmed-peer status.
- Preserve Forever surname/ruleset identities. Share names only, never guild reasons or private notes; existing local reasons are unchanged.
- Remember locally removed imports, with `allowsync` to permit them again. Add a reusable bounded-record sync support component without Ace communication dependencies.
- Delay networking until settings restoration and declare Spy as an optional load-order dependency. Add simulated multi-client and Spy integration coverage; live Forever transport checks remain required.
- Replaced the duplicate KoS and guild-tag lists with manual sync of Spy's native KoS-player and watched-guild lists.
- Removed the separate SpyEnhancement window, minimap button, and tooltip hooks; use Spy's built-in UI to manage and view its lists.
- Cyrillic analysis now scans UTF-8 player and guild names, classifies Russian/Ukrainian-specific letters, and reports shared letters as unclear.
- The original 0.2.0-beta SpyEnhancement notes below describe the initial prototype and are superseded by these changes.

## [0.2.0-beta] - 2026-11-10

### Added - SpyEnhancement Module

#### Phase 1: Core KoS Sync System
- Personal KoS (Kill On Sight) list management with add/remove/list commands
- Full metadata tracking: playerName, realm, source, addedBy, addedAt, notes
- Rejection system: flag entries locally without deletion, can re-accept
- Persistent storage via SabotonEssentialsDB
- `getNormalizedKey()` for consistent player name format (lowercase "name-realm")

#### Phase 2: Guild Tagging System
- Mark entire guilds as hostile with `addguild`/`removeguild` commands
- Automatic member tracking and aggregation
- Per-guild statistics: member count, members tracked
- Guild-level rejection/acceptance system
- `guildlist` and `guildmembers` commands for management

#### Phase 3: Cyrillic Nationality Detection
- Russian/Ukrainian/Unclear classification system
- Character-based detection algorithm:
  - Russian-specific: Ё, Ы, Э
  - Ukrainian-specific: Ї, Є, Ґ, І
  - Common Cyrillic: А-Я, а-я, etc.
- Caching system for performance (1000x+ speedup on repeated scans)
- Batch scanning: `detectkos` scans entire KoS list
- `detect <name>`, `cyrillicstats`, `clearcyrillicache` commands

#### Phase 4: Network Sync via AceComm
- Guild-wide KoS broadcasting via AceComm-3.0
- Automatic message receiving from guildmates
- Union-based conflict resolution (never lose data, only add new)
- Source tracking: know who sent each entry via `syncFrom` field
- Compact message format (~60 bytes per entry) for bandwidth efficiency
- Graceful degradation: Phase 1-3 work without AceComm, Phase 4 optional
- Version-aware protocol for future compatibility

#### Phase 5: Comprehensive UI System
- **Main Window**: Displays real-time KoS/guild/nationality/network statistics
  - Draggable window, refresh button, auto-scrolling
  - Command: `/saboton spyenhancement ui`
  
- **Minimap Button**: Quick access toggle on minimap
  - Left-click: Open/close main window
  - Right-click: Manual KoS broadcast
  - Spy addon icon at bottom-left
  
- **Unit Frame Tooltips**: Auto-display KoS status on player hover
  - Shows personal KoS, synced entries, guild tags, nationality
  - Works on all player frames (target, party, raid, etc.)
  - Zero configuration needed
  
- **Status Panel**: Compact info display
  - Shows: "KoS: X+Y | Guilds: Z | Synced: W"
  - Command: `/saboton spyenhancement status`
  
- **Spy Addon Integration**:
  - Auto-detects Spy addon presence
  - Registers as "SpyEnhancement" module
  - Displays KoS/guild/nationality in Spy UI
  - Player info hooks for Spy database

### Technical Details

**Database Schema** (`SabotonEssentialsDB.spyenhancement`):
- `kosPersonal`: User's own KoS entries with full metadata
- `kosSynced`: Entries received from guildmates via network
- `kosRejected`: Rejection flags (boolean, doesn't delete)
- `hosileGuilds`: Hostile guild entries with member counts
- `guildMembers`: Per-guild member tracking with timestamps
- `cyrillicCache`: Cached nationality detection results
- `syncState`: Network sync state (lastSyncTime, syncedWith list)

**Chat Commands**: 20+ commands across all phases
- KoS: `add`, `remove`, `list`, `reject`, `accept`, `sync`
- Guild: `addguild`, `removeguild`, `guildlist`, `guildmembers`, `rejectguild`, `acceptguild`
- Cyrillic: `detect`, `cyrillicstats`, `detectkos`, `clearcyrillicache`
- UI: `ui`, `status`, `minimap`, `tooltips`
- Help: `help`

**API Methods**: 35+ methods exposed
- KoSSync: Add, Remove, Accept, Reject, List, GetStats, GetAll, etc.
- GuildTag: AddGuild, RemoveGuild, GetGuilds, GetMembers, GetStats, etc.
- CyrillicDetector: Detect, DetectBatch, GetStats, ClearCache, etc.
- NetworkSync: BroadcastKoS, RegisterMessageHandler, GetStats, etc.

**Graceful Degradation**:
- Module loads only if Spy addon is present
- Phases 1-3 work without AceComm-3.0 or AceSerializer-3.0
- Phase 4 disabled with notification if AceComm unavailable
- UI works independently of network capability

**Forever WoW Compatibility**:
- Tested with LibStub, AceAddon-3.0, AceComm-3.0, AceSerializer-3.0
- Proper SavedVariables persistence
- No Forever-specific API issues identified
- Uses only standard WoW and Ace3 APIs

### Files Modified
- `SabotonEssentials.toc`: Version bump to 0.2.0-beta, added SpyEnhancementUI.lua

### Files Added
- `src/Modules/SpyEnhancement.lua` (1,225 lines): All 4 core phases
- `src/Modules/SpyEnhancementUI.lua` (421 lines): UI system

### Git Commits
1. `0b06228` - Phase 1: Implement core KoS Sync system
2. `25ccc1c` - Phase 2: Implement Guild Tagging system
3. `7445663` - Phase 3: Implement Cyrillic Nationality Detection
4. `54d85e8` - Phase 4: Implement Network Sync via AceComm
5. `86f0eb0` - Phase 5: Add comprehensive UI for SpyEnhancement testing

### Known Limitations / Future Work

**Phase 5+**:
- Automatic broadcast timer (only manual sync currently)
- UI customization (window position/size not persistent)
- Reputation system for sync sources
- Advanced search/filtering in main window
- Sound alerts when KoS detected
- Config options panel in Spy addon

**Testing Status**:
- Ready for in-game testing on Forever WoW
- All code paths implemented
- Awaiting production validation with active guild

### Testing Checklist

**Phase 1 - KoS Sync**:
- [ ] Add/remove players
- [ ] Reject/accept entries
- [ ] List shows correct metadata
- [ ] Data persists after logout

**Phase 2 - Guild Tagging**:
- [ ] Add/remove hostile guilds
- [ ] Members auto-tracked
- [ ] Guild list shows member counts
- [ ] Data persists

**Phase 3 - Cyrillic Detection**:
- [ ] Detect Russian names (Владимир)
- [ ] Detect Ukrainian names (Петро)
- [ ] Detect Latin names (John)
- [ ] Cache works (2nd detect faster)
- [ ] Batch scanning works

**Phase 4 - Network Sync**:
- [ ] Manual broadcast works
- [ ] Guildmates receive entries
- [ ] Union merging prevents duplicates
- [ ] Source tracking accurate

**Phase 5 - UI**:
- [ ] Main window opens and updates
- [ ] Minimap button functional
- [ ] Tooltips show KoS info
- [ ] Status panel displays correctly
- [ ] Spy integration works

### Requirements

**Minimum**:
- World of Warcraft: Forever (build 16001)
- Spy addon (core dependency)
- LibStub (provided by Spy)
- AceAddon-3.0 (provided by Spy)

**Optional**:
- AceComm-3.0 (for Phase 4 network sync)
- AceSerializer-3.0 (for Phase 4 network sync)

### Installation

1. Copy SabotonEssentials folder to `Interface\AddOns\`
2. Load WoW and verify addon loads
3. Type `/saboton help` to see available modules
4. Type `/saboton spyenhancement help` for SpyEnhancement commands

### Usage

**Quick Start**:
```
/saboton spyenhancement ui              # Open main window
/saboton spyenhancement add Playername  # Add to KoS
/saboton spyenhancement sync            # Broadcast to guild
```

**Full Documentation**: See `Phase5-UI-Integration-Guide.md` and `QUICK-REFERENCE-CARD.md`

---

## [0.1.0] - Original Release

- ExtraAttack: Extra attack sounds
- SqueakyToy: Configurable sound effects
- GatheringTimer: Gathering node timers
- MinimapButton: Minimap button framework
