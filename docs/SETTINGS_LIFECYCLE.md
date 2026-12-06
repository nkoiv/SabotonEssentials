# Settings lifecycle

This describes the current behavior of `src/Core.lua`. WoW owns the account-wide `SabotonEssentialsDB`
and per-character `SabotonEssentialsCharDB` SavedVariables and writes them on reload or normal logout. Client-specific
limitations are documented in the README's Configuration section.

## Initialization and restore

Modules register at file load time. When this addon receives `ADDON_LOADED`,
Core reads `disabledModules` and calls `OnEnable` only on enabled non-options modules, restores settings, and finally
enables the options UI. Module iteration uses `pairs`: do not rely on an order
between modules within a phase.

Consumables settings and state are restored from the per-character database.
If that character has no consumables table yet, Core initializes it from the
legacy account-wide consumables snapshot, or an empty table if none exists.
The legacy snapshot is retained for other characters to inherit. Module enable
switches remain account-wide, and migration also occurs for inactive modules.

Switch changes apply after reload, except Chat Tabs also stops immediately.
Inactive modules do not receive restore, `FinishRestore`, or command dispatch.
The options UI and module switches remain available to re-enable them.

For each module with a saved table, restore calls `LoadPersistentState` first
when present, then iterates its current options schema in array order. It
applies non-transient options through their normal setters if the saved value
has the expected type: booleans for checkboxes, finite numbers for sliders,
and strings for other option types. Setters remain responsible for their own
range and choice validation. Missing or type-invalid values leave existing
values alone. A module without a saved table does not receive
`LoadPersistentState`.

After all modules have applied their saved values, Core allows saving and calls
every active module's `FinishRestore`, passing its saved `state` or `nil`. Modules may
use this phase for work that requires settings from all modules to be restored.
The options UI starts afterward. Do not rely on the relative order of
`FinishRestore` calls.

## Saving

`addon.SaveSettings()` does nothing before the first restore has applied its
values or while saved values are being applied. This prevents a setter or initialization
callback from overwriting the original database partway through restore.
Saving is allowed during `FinishRestore`.

Each save replaces the database with a version 1 snapshot of registered modules.
Core calls each active module's current `GetOptionsSchema` and saves non-transient
options that have a key and getter. It also saves `GetPersistentState()` as
the module's `state`, if provided. Consumables snapshots are instead saved in
the per-character database; any legacy account-wide snapshot is left unchanged.
Unknown modules and keys from a previous
database are not copied forward, except that an inactive registered module's
complete prior settings are retained until it is active again. The separate
`disabledModules` table stores true entries for disabled modules; legacy Spy
data is retained while Spy Enhancement is inactive so it can still migrate.
A module without a schema or persistent state
is omitted. Schemas are rebuilt on each save and restore rather than cached,
because some modules generate options dynamically.

Option schemas are also consumed by the settings UI, and their setters may have
side effects. When changing a schema or restore ordering, keep the existing
saved keys compatible and test initialization, UI changes, commands and
reload behavior. `tests/test_settings_lifecycle.lua` checks Core's phase and
snapshot contract; `tests/test_persistence.lua` exercises actual modules with
mocked WoW APIs. Neither replaces in-game reload and relog testing.
