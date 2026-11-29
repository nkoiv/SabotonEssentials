# Forever live-testing checklist

Use this as a scenario guide, not a claim that the checks have passed. Select
the relevant scenarios for the change being tested; some require multiple
clients, a group, or combat. The [README](../README.md) contains feature
defaults, commands, limitations and the full release procedure.

## Record the conditions

- Addon version and commit or local changes; Forever client version/build.
- Other relevant addons and versions, group size, zone or instance, and whether
  the character was in combat or subject to chat restrictions.
- Settings used, exact steps and observed result, including errors and whether
  the result was reproducible. Note untested scenarios rather than marking
  them as passes.
- Review screenshots and chat/debug output before sharing: they may contain
  character names, guild scope or other player information.

## General and persistence

- [ ] Load the addon, open its native Options pages, and exercise affected
      controls. Where the client lacks native Settings, check the fallback
      panel instead; mock tests do not load XML templates.
- [ ] Check the inline option explanations wrap without overlapping controls,
      including Miss Alerts and the paged Party Cooldowns fallback window.
- [ ] Change an affected setting or position, `/reload`, and check whether it
      returns. Repeat after a normal full logout and relog.
- [ ] Record the client build and distinguish addon save behavior from the
      documented Forever SavedVariables reload issue. Do not treat a failed
      relog as a confirmed addon regression without checking that limitation.
- [ ] For changed movable windows or anchors, check ordinary unlocked dragging,
      Alt-drag while locked, and the out-of-combat restriction.

## Party Cooldowns

Use two updated clients when checking reports; confirm the display and sharing
toggles independently. See the [Party Cooldowns guide](PARTY_COOLDOWNS.md) for
the full beta checklist and state meanings.

- [ ] Compare readable casts and reports out of combat and in combat, including
      a member without the addon, range changes, restrictions and recovery.
- [ ] Check Soulstone application and consumption, Shield Wall active timing
      including talents and early cancellation, and Innervate cast estimates.
      Unknown or restricted data must not be presented as confirmed readiness.
- [ ] Check party/raid transitions, surnames, death and disconnects. Check reload
      and full relog during a countdown, noting that restored timers are
      estimates and SavedVariables may not reload on affected clients.
- [ ] Check the preview, movement and paging without interpreting simulated rows
      as transmitted data.

## AutoGhetto

Use two consenting clients with this version of SabotonEssentials. Start with
the requester alone in a dungeon and the opted-in helper alone in the overworld;
do not test with an unrelated group or an instance you cannot safely leave.
This feature has not yet been verified in game.

- [ ] Start from the settings button and confirm Who results, addon whisper
      delivery, matching invite auto-acceptance, leadership transfer, group
      departure, and the actual destination. Record failures or blocked actions.
- [ ] Check the helper explanation is readable and does not overlap controls
      in native and fallback options at the usual UI scale.
- [ ] Check the hearthstone button appears only while alone in a dungeon, at
      three-quarters screen width initially. Drag its header out of combat,
      reload and verify its saved position; check combat blocks dragging.
- [ ] Start and cancel from the button. With no helper responding, check the
      status changes from Searching to No helper and that a retry is possible.
- [ ] Confirm an opted-out, grouped, in-combat, or instanced helper does not
      respond or accept. Confirm unrelated and expired invites are not accepted.
- [ ] Change or cancel the request during each phase, add an unrelated party
      member, and test combat and zone changes. Check that the addon does not
      promote or leave an unexpected group; a sent invite may still be accepted.
- [ ] Check crowded Who results, different level ranges and names, repeated
      attempts, restrictions, and another addon using Who. Verify opt-in restore
      after reload and relog, accounting for the SavedVariables limitation.

## Tank Target and nameplates

- [ ] Check the player's target, another tank's target, multiple tanks and
      target swaps, including a sole remote tank in an instance.
- [ ] Check shield/initial visibility and threat labels on friendly, hostile
      and dead units, including restricted or unavailable values. Unknown
      information should not be guessed.
- [ ] Check anchoring with the relevant nameplate addon, when present, as well
      as default nameplates. Record missing or misplaced bars and errors.

## Mob and gathering timers

- [ ] For configured mobs, check readable target/nameplate observation and
      `UNIT_DIED` detection; compare with manual timers and use
      `/saboton mobtimer status` to record counters. Distant, unobserved or
      restricted identities may not be detected.
- [ ] Verify gathering loot triggers and celebrations against actual node loot.
      Missing source or self-loot information can prevent confirmation.

## Spy guild sync

Use test entries and two consenting clients with Spy and compatible Saboton
versions in the same guild and list scope. Do not use cleanup on real lists
without reviewing its consequences in the README.

- [ ] Perform a two-client exchange and inspect confirmation and both Spy lists;
      test optional reason sharing and preservation of existing local reasons.
- [ ] Check restriction transitions, disconnect/reconnect, and a fresh manual
      retry after interruption. Record whether each peer actually confirmed.
- [ ] Where feasible, exercise larger groups and both native/fallback dashboard
      layouts. A confirmed per-peer exchange does not guarantee guild-wide
      convergence.

See the [guild sync implementation notes](GUILD_SYNC_IMPLEMENTATION.md) for
known validation limits and the README's sync guide for troubleshooting.
