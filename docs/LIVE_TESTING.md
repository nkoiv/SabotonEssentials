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
- [ ] In native and fallback Options, check that each module page's master
      switch and reload reminder fit on one row above its divider and feature
      settings. Check the Modules overview, and that disabled pages still offer
      re-enabling. Disable Chat Tabs with another chat addon active, verify
      polling stops immediately and after reload, then re-enable and reload to
      confirm its previous settings return. Check secret-focus warnings.
- [ ] Disable another module and the minimap button, reload, and verify neither
      initializes; use `/saboton options modules` to re-enable them. Check the
      minimap timer menu with either timer module disabled.

## Chat Tabs

- [ ] Enable **Hide chat buttons**, scroll chat up, then drag the scrollbar to
      the bottom while holding the left mouse button. Controls should remain
      visible until release, then hide. Release both inside and outside chat;
      moving the pointer afterward must not keep scrolling. Repeat with
      another chat addon enabled and with multiple chat windows.
- [ ] Verify mouse-wheel scrolling and the return-to-bottom button still work,
      and that turning off **Hide chat buttons** restores the controls.

## Extra Attack

- [ ] Check the yell toggle defaults off and the message field works in native
      and fallback Options. Enable it, change the message, reload and relog.
      Verify nearby players see one yell per qualifying multi-hit burst and
      none below the minimum or with the toggle off. Test combat-end flushing,
      `/saboton extraattack test`, and any client or server chat restrictions.

## Travel Enhancements

- [ ] Check both music checkboxes default to off and the shifting sound defaults
      to Wark for Skyborne and off for other races. Check explicit Off survives
      reload and the default follows the character's race. Enable each independently;
      shift into and out of Travel Form, switch between other
      forms, mount and dismount. The wark should play once on entry to Travel
      Form, and the theme should loop while either enabled condition applies.
      Change settings while shifted or mounted and check reload and relog.
- [ ] Verify native and fallback options, the music volume setting, zoning while
      shifted, and interactions with other addons that use PlayMusic. Check a
      non-druid and note any client restrictions or missing playback.

## AoE Taunt

- [ ] Check the clockwise radial shading on both duration icons, with seconds
      above the sweep and no duplicate Blizzard countdown text. Verify resizing,
      new casts and expiry; previews and cancelled timers must have no sweep.
- [ ] Check Tank Helper's single module switch and its Miss Alerts, AoE Taunt
      and Disarm sections in native and paged fallback Options. Verify each
      feature toggle is independent and old disabled timer modules migrate.
- [ ] In combat, cast Challenging Shout and Challenging Roar on their respective
      classes. Confirm the correct spell icon and a six-second countdown for each;
      the warrior cast event has been observed, but the druid event is unverified.
- [ ] Check the preview, size, normal unlocked drag and locked Alt-drag outside
      combat. Verify position and options after reload and relog; the countdown
      and preview should not restore.
- [ ] Check each Say announcement independently, with both enabled and both
      disabled. Expiry is an estimate, including when a cast misses or targets
      are immune; disabling or reloading must not announce an expiry.
- [ ] Check native and fallback options, restricted or missing cast data and the
      behavior when the timer is disabled. Other casts must not start it.

## Disarm

- [ ] Confirm the Forever tooltip duration and compare the estimated countdown
      with the visible debuff on a successful Disarm. Check the icon appears next
      to the AoE Taunt default, and test preview, size, movement and persistence.
- [ ] With `/saboton missalerts start`, record the cast and outcomes for misses,
      dodges, parries, immunity, a target with no weapons, and successful casts.
      Compare event ordering and timing with the 0.1-second heuristic; test alone
      and with other attackers, noting false positives and missed failures.
- [ ] Test target changes and other casts during and after the correlation
      window; check the independent Say announcements and no announcements
      on a suppressed or cancelled timer. Check native and fallback options.

## Consumables

- [ ] Enable Always show in capital cities with raid-only and instance-only
      filters while solo. Check faction capitals and their interiors, Everlook,
      Gadgetzan and Powerfuse Port, then leave each town. Check combat-deferred
      transitions, battleground hiding, reload and per-character persistence.
      Verify Powerfuse Port's exact subzone name and non-English clients.
- [ ] Check the Recovery filter fits and lists the major healing potion,
      mana potion, healthstone and Thistle Tea. Use each, verify bag counts and unavailable
      hiding, and test improved healthstone variants and combat-deferred variant
      changes. Confirm Flank au Poivre's item and shared agility buff in Forever.
- [ ] On a rogue and another class, check the separate poisons bar defaults,
      the independent enable/lock controls, manager search and bag filters,
      item counts, dragging and per-character persistence. Check it still works
      with the consumables bar disabled, while solo, and in a battleground.
- [ ] Select an automatic family before opening Poisons: its item action should
      be unavailable and its count unknown. Open the profession and verify the
      highest learned rank, even if lower ranks are in bags. Train a higher rank,
      refresh the profession, and check the new rank, combat-deferred changes,
      reload and relog. Check unavailable/secret recipe data, another profession,
      and that the saved choice cannot leak between characters. Confirm that
      Show all ranks reveals independent manual selections and hiding the rows
      leaves previously selected ranks on the bar.
- [ ] Verify each available poison item and rank in Forever. Click to apply to
      each hand, including in combat and with ActionButtonUseKeyDown on/off.
      Shift-click must never apply an item: open the quantity dialog, open the
      Poisons profession, and craft multiple units with one Craft click.
      Check missing/unknown recipes, missing reagents, an invalid quantity,
      another profession open, an interrupted or active batch, combat, and
      clients where the crafting APIs are unavailable. Record whether Forever
      exposes poison recipes through the trade-skill APIs and honors the batch.
- [ ] With the bar locked, combine Raid only and Only in instances: verify it
      appears only while both in a raid group and in an instance. Check party
      and solo modes, entering and leaving instances, combat-deferred changes,
      the unlocked drag handle, and persistence after reload and relog.
- [ ] Enter and leave a battleground with the bar locked and unlocked; verify it
      is hidden by default, including its drag handle, and returns afterward.
      Disable the option and verify normal visibility in a battleground, then
      reload and relog to check the per-character setting. Check transitions and
      option changes in combat apply after combat ends; arenas remain unaffected.
- [ ] On two characters, change tracked items, visibility, weapon items and all
      bar positions independently. Reload and relog each character to verify their
      own settings return. For an existing installation, verify each character
      initially inherits the old account-wide settings, including when the
      module is disabled, then keeps subsequent changes separate.
- [ ] Open Manage consumables from native and fallback options. Check search,
      the opaque background, selected filter states, Clear filters, all category
      buttons and All/Tracked/In bags filters, scrolling and
      tooltips; owned items should be highlighted and sorted first. Move items
      into and out of bags while the manager is open, change a weapon item,
      and verify counts, ordering and search results refresh. Select and
      deselect rows, including during combat, and check persistence after reload.
- [ ] With an existing configuration, verify its old selection and position
      remain on bar 1. Add bars, track the same item on different bars, and
      confirm selections are independent. Check new bars start offset, then use
      the manager's selected-bar lock to unlock and move each bar separately,
      lock them independently, and verify shared group/location/battleground
      visibility. Check selections, locks and positions after reload and relog;
      the separate Poisons bar should remain unchanged.
- [ ] Drag an unlocked bar from its icons and Alt-drag a locked bar, including
      at screen edges. Confirm dragging never uses an item, normal and
      confirmation clicks still work, combat prevents movement, and Reset
      position recovers an off-screen bar without changing other bars.
- [ ] Cancel and confirm removal of an extra bar, including one between two
      others. Check bar 1 cannot be removed, later bars retain their settings,
      removal is unavailable during combat, and removed bars stay gone on reload.
- [ ] Check the grouped native and paged fallback settings, manager launchers,
      shortened labels and unlocked-bar guidance at different UI scales.
- [ ] Check the Drinks filter and each Rumsey Rum and Gordok Green Grog item:
      confirm item use, buff detection and expiration, including how the drinks
      interact with one another and food buffs on Forever.
- [ ] Check Potion of Demon Slaying and Potion of Beast Slaying in the Potions
      filter: verify item use, their respective buffs and expiration in Forever.
- [ ] Select several elixirs, flasks, foods and protection potions individually.
      Verify their Forever item IDs, buff IDs, icons, bag counts, active and
      missing states, timers, expiration and early shield depletion. Include
      Elixir of Cunning, Elixir of Holy Power, Grilled Squid and Steaming Stag
      Steak; check that colored status borders do not obscure the item icons.
- [ ] Select items from each category and check the bar order: flasks, elixirs,
      other items, weapons, food, drinks, potions, then the separate protection
      row. Check wrapping and reordering after hidden items appear or disappear.
- [ ] Check foods with a shared effect but different strengths, such as Nightfin
      Soup and Baked Salmon, and both Firewater items. Verify the shared-effect
      warning and that the icons do not claim to distinguish item or strength.
- [ ] With an item absent from bags, check the default gray icon and enable
      Hide missing buffs when out of items. Verify it remains visible while its
      buff is active or unknown, disappears when the buff ends, and returns
      when the buff is active or the item is acquired. Check layout gaps and
      repeat for a weapon application item and a protection potion. Verify buff,
      stock and option changes during combat update the layout after combat ends.
- [ ] Left-click each type with and without items in bags; verify secure item
      use, game cooldowns and food's delayed Well Fed effect. Repeat with
      ActionButtonUseKeyDown enabled and disabled.
- [ ] Check confirmation modes Never, For flasks (the default), and For all
      consumables, including weapon items. Verify the first click does not use
      an item, the Confirm indicator appears, the second click uses it once,
      and moving away or hiding the bar cancels it. Repeat in combat and with
      both ActionButtonUseKeyDown settings; change the mode in combat and verify
      the prior mode remains effective until combat ends.
- [ ] Select main-hand and off-hand reminders and their oil or stone items.
      Check application prompts, weapons with no temporary enchant, both hands,
      imbues and simultaneous imbue/oil if supported. Check no off-hand weapon.
- [ ] Exercise Always, Party or raid and Raid only while solo, in a party and
      in a raid. Test unlock/drag/lock, many selected icons, protection-row
      wrapping, native and fallback options,
      and restoration across reload and relog.
- [ ] Change settings, group and weapon items in combat. Verify protected
      buttons retain their previous action until combat ends, then update;
      restricted buff reads show unknown rather than a false missing state.

## Guild Discord label

- [ ] With Prat enabled, enter `GD` in Chat Tabs options and press Enter; confirm
      new Guild Discord messages show `[GD]` without changing the sender, message,
      or links. Repeat without Prat and with other chat addons used by the player.
- [ ] Try a custom label, clear it to restore the original, and disable Chat Tabs.
      Verify native and fallback options, slash commands, `/reload`, and relog.
      Confirm other channels remain unchanged and report any addon conflicts.

## Party Cooldowns

Use two updated clients when checking reports; confirm the display and sharing
toggles independently. See the [Party Cooldowns guide](PARTY_COOLDOWNS.md) for
the full beta checklist and state meanings.

- [ ] Compare readable casts and reports out of combat and in combat, including
      a member without the addon, range changes, restrictions and recovery.
- [ ] Check Soulstone application and consumption, Shield Wall active timing
      including talents and early cancellation, Innervate cast estimates, and
      Mage Evocation cooldown and active-effect timing.
      Unknown or restricted data must not be presented as confirmed readiness.
- [ ] Check party/raid transitions, surnames, death and disconnects. Check reload
      and full relog during a countdown, noting that restored timers are
      estimates and SavedVariables may not reload on affected clients.
- [ ] Check the preview, movement and paging without interpreting simulated rows
      as transmitted data.
- [ ] Set row height to 16, 31 and 32 pixels in native and fallback Options.
      Verify compact active/cooldown text is readable at minimum width, tall rows
      use two lines, effect start/end does not move rows, and height survives reload.

## Lava Swim

The user reported that lava jumping worked in a Forever test. The exact test
conditions and coverage of the scenarios below were not recorded.

- [ ] In a safe lava location, toggle `/saboton lavaswim` on, take several
      consecutive ticks without jumping, and compare event timestamps with the
      assumed two-second interval. Confirm the bar synchronizes on each tick.
- [ ] Swim near the surface and jump at the jump marker. Compare predicted
      ticks with actual damage across multiple jumps, latency conditions, and
      terrain; the 0.7-second marker is inherited from the old aura.
- [ ] Check jump detection while swimming and falling, missed jumps, other
      fire damage, water, leaving lava, and enabling or disabling mid-cycle.
      Record `/saboton lavaswim status` and any secret-value warnings.
- [ ] Check marker adjustment and dragging in Options, restoration after
      reload, and that activation and the running estimate do not persist.
- [ ] Check the Options toggle, macro instructions and marker display in native
      and fallback settings. Create the macro as instructed, drag it to an
      action bar, and verify repeated clicks toggle the timer.
- [ ] In native and fallback Lava Swim Options, select each bar color while
      synchronized; confirm bright red, white and green are solid and readable,
      the outlined text stays readable on filled and empty parts, and the jump
      marker turns black on green. Confirm the timer does not reset, changing
      back to dark red restores the original texture, and color survives reload.

## AutoGhetto

Use two consenting clients with this version of SabotonEssentials. Start with
the requester alone in a dungeon and the opted-in helper alone in the overworld;
do not test with an unrelated group or an instance you cannot safely leave.
The helper-invites flow has not yet been verified in game. An earlier
background Who search timed out for an unknown reason; repeat the checks
below to investigate that failure and other scenarios.

- [ ] Enable `/saboton autoghetto debug on` on both clients and capture the
      Who request, event or timeout, candidate filtering, and helper messages.
      Debug output contains player and guild names; review before sharing.
      Confirm `/saboton autoghetto debug off` and reload disable the trace.
- [ ] Start from the settings button and confirm Who results, addon whisper
      delivery, the helper's invite, requester auto-acceptance, helper leadership
      without promotion, group departure, and the actual destination. Record
      failures or blocked actions.
- [ ] Queue the helper for a battleground before the request and verify that
      the queue remains intact through the invite and group departure.
- [ ] With several non-hosts ahead of an opted-in helper in Who results, record
      Who latency and time to the invite. Check the first eight probes, later
      pacing, and any throttle retries in debug output, including repeated
      searches and another addon sending messages. Confirm the full handoff.
- [ ] Confirm the accepted invite popup closes after the requester joins, while
      unrelated or manually accepted invitations are left alone.
- [ ] Confirm a background Who search does not open the Who window, and that
      normal Who/Friends updates work after a result, cancellation or timeout.
      Also open the window manually during a search and check its behavior.
- [ ] Record the requester's chat messages during departure; check delayed
      roster and leader information and confirm no promotion is attempted.
- [ ] Check the helper explanation is readable and does not overlap controls
      in native and fallback options at the usual UI scale.
- [ ] Check the hearthstone button appears only while alone in a dungeon, at
      three-quarters screen width initially. Drag its header out of combat,
      reload and verify its saved position; check combat blocks dragging.
- [ ] Start and cancel from the button. With no helper responding, check the
      status changes from Searching to No helper and that a retry is possible.
- [ ] Confirm an opted-out or grouped helper does not respond or invite.
      Test a solo, opted-in helper in an instance and in combat, including
      transitioning into either state after offering. Record whether the
      client allows the helper to invite and the requester to accept, and that
      the helper is leader before the requester leaves. Confirm unrelated and
      expired invites are not accepted.
- [ ] Change or cancel the request during each phase, add an unrelated party
      member, and test combat and zone changes. Check that the addon does not
      leave an unexpected group; a sent invite may still be accepted manually.
- [ ] Check crowded Who results, different level ranges and names, repeated
      attempts, restrictions, and another addon using Who. Verify opt-in restore
      after reload and relog, accounting for the SavedVariables limitation.
- [ ] Enable guild-only search on the requester and check that opted-in
      guildmates at different levels can respond while other guilds cannot.
      Try without a guild and with an unavailable guild name, then disable the
      setting and check ordinary searches. Confirm the setting survives reload.

## Tank Target and nameplates

- [ ] Check the player's target, another tank's target, multiple tanks and
      target swaps, including a sole remote tank in an instance.
- [ ] Check shield/initial visibility and threat labels on friendly, hostile
      and dead units, including restricted or unavailable values. Unknown
      information should not be guessed.
- [ ] Check anchoring with the relevant nameplate addon, when present, as well
      as default nameplates. Record missing or misplaced bars and errors.
- [ ] Try each threat anchor, including secret threat/lead selection, on default
      and addon nameplates. Enable the separate current-target display; drag
      its idle preview, lock it, reload, and check its saved position and
      threat, hostility and dead-target filtering with and without nameplates.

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
