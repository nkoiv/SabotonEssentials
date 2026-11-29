---
applyTo: "src/Modules/**/*.lua"
---

# Adding a SabotonEssentials module

Use these instructions when adding a feature module or changing a module's
registration, options, or saved state. Keep the change focused on the feature
and follow the existing patterns in `src/Modules/`, `src/Support/`, and `tests/`.

## Before implementation

- Read `src/Core.lua`, the relevant helpers in `src/Support/`, and one or two
  modules with similar lifecycle or UI needs. Reuse shared helpers instead of
  duplicating them.
- Identify the user-visible behavior, defaults, unsupported-client behavior,
  events or APIs required, and how the behavior can be tested without WoW.
- Keep independent logic out of the WoW-facing module when it can be tested as
  a small support component.

## Registration and lifecycle

- Put the feature in `src/Modules/<FeatureName>.lua`. Start with
  `local _, addon = ...`, define one module table, and register it once at file
  scope with `addon.RegisterModule("<stable-lowercase-key>", Module)`.
- Add the file to `SabotonEssentials.toc` after every support file it uses and
  before `src/Options.lua`. The TOC order is the dependency order; do not rely
  on the order in which Core iterates registered modules.
- Core calls `OnEnable` before applying saved settings. Initialize frames and
  event handlers safely with defaults, and make option setters update already
  initialized runtime state. Use `FinishRestore` only for work that needs all
  modules' settings to have been applied; it runs after restore for every
  module and may receive `nil`.
- Core dispatches `/saboton <module> ...` to `HandleCommand`. Implement a
  handler for the module, including useful usage feedback for invalid input.

## Options and persistence

- Expose settings through `GetOptionsSchema()` using the existing options UI
  schema (`checkbox`, `slider`, and `dropdown` controls). Each persistent
  option needs a stable `key`, matching `get` and `set` functions, a useful
  label, and an accurate default. Add tooltips and section names where they
  clarify behavior.
- Use a concise schema `description` for important page-wide context or an
  option's `description` for less obvious behavior that should be visible next
  to its control. Native Settings and module-specific schema fallback windows
  render these descriptions; check wrapping and section paging in game.
- Make setters validate their input and apply the change immediately. Keep
  saved keys stable; validate and bound values restored from older or malformed
  data rather than assuming it is valid.
- Core persists checkbox values as booleans, slider values as finite numbers,
  and other option values as strings. Mark session-only options `transient`.
- Use `GetPersistentState()` / `LoadPersistentState(state)` for structured
  data that is not represented by options. Return plain SavedVariables-safe
  tables, tolerate missing or malformed fields, and do not assume load is
  called when no saved module state exists.
- Call `addon.SaveSettings()` when a module-side action changes persistent
  state outside the options UI or normal `/saboton` command dispatch.

## Tests and user-facing updates

- Add focused coverage in `tests/test_<feature>.lua` for the behavior and
  failure cases introduced by the module. Use the existing mocked WoW APIs and
  test harness patterns; avoid depending on a live client for unit tests.
- If the module changes saved state, TOC loading, or restore behavior, cover
  that path as well. `tests/test_persistence.lua` exercises real modules
  through the TOC-order harness; `tests/test_settings_lifecycle.lua` covers
  Core's shared restore contract.
- Update the relevant module and command sections in `README.md`, and update
  `CHANGELOG.md` when the repository's release notes require it. Describe
  defaults, limitations, and any in-game-only checks.
- Run the focused Lua test(s), then the full Lua 5.1 suite (`tests/test_*.lua`)
  when practical. Record any checks that still require an in-game reload or
  group scenario in `docs/LIVE_TESTING.md`.

## Completion checklist

- The module is listed in the TOC after its dependencies and registers one
  unique command key.
- Defaults work before saved settings are restored; restored settings update
  runtime behavior and malformed state is harmless.
- Options, slash commands, persistence, and cleanup paths have focused tests
  where applicable.
- README/release notes and live-testing notes match the implemented behavior.
