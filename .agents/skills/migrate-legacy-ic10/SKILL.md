---
name: migrate-legacy-ic10
description: Clean up and migrate a legacy Stationeers IC10 script into this repository's .script package layout, with appropriate Toolkit simulations, tests, and documentation. Use when asked to package, modernize, or prepare a legacy IC10 script for the repository's checks.
argument-hint: Path to the legacy IC10 script
---

# Migrate a legacy IC10 script

Follow the repository's `AGENTS.md` and existing package conventions. Complete
the migration, tests, documentation, and validation together; do not migrate
unrelated scripts just because they are nearby.

## 1. Understand the script

- Identify the requested script and any genuinely related programs, fixtures,
  documentation, and references. If the target or intended grouping is
  ambiguous, ask before moving files.
- Trace its behavior before editing: hardware and pins, batch-device names and
  networks, settings, persistent state, startup and loop timing, thresholds,
  branch targets, and failure or missing-device behavior. Check in-game
  assumptions against available Toolkit references or ask the user; do not
  infer device behavior from a simulator alone.
- Preserve existing behavior during cleanup unless the user requests a change.
  Point out uncertain or potentially incorrect behavior and ask before changing
  its intended semantics.

## 2. Package and clean up

- Move the script into `<appropriate-directory>/<name>.script/`, keeping
  top-level IC10 programs directly in that directory. Put only closely related
  programs in the same package; use separate packages for unrelated scripts.
- Put Toolkit `.icsim` fixtures and `.ictest` suites directly under `tests/`.
  Update affected relative paths and repository references. Remove the old
  legacy path as part of the move; do not overwrite existing work.
- Make focused readability and compatibility improvements without changing
  observable behavior. In particular, preserve numeric and relative branch
  destinations, register and stack use, device operations, timing, and
  persistent settings. Check for game and Toolkit syntax differences instead
  of silently changing unsupported operations.

## 3. Add simulations and tests

- Create realistic Toolkit fixtures with the correct program path, devices,
  pins, networks, and relevant initial fields or slots. Use separate scenarios
  when the hardware configuration differs.
- Test meaningful observable behavior: startup, normal operation, boundaries,
  transitions, and relevant optional-device or error cases. Include regression
  cases for any behavior changed or fixed as part of the request. Avoid tests
  that merely repeat constants or implementation details.
- Model external inputs explicitly when Toolkit does not simulate the device's
  physics or environment. Do not invent device behavior or treat a passing
  simulation as proof of in-game behavior that the fixture does not model.

## 4. Document and validate

- Write the package `README.md`: purpose, in-game hardware and connections,
  pin assignments and configuration, operation, and test commands. Explain
  what each test suite verifies and which simulation supplies its hardware
  scenario. Describe simulator limitations and any required build/deployment
  steps.
- Run the package checks and tests, then the configured pre-commit checks for
  the existing changed files:

  ```sh
  ic10 check path/to/name.script
  ic10 test path/to/name.script/tests
  prek run --files <existing-changed-files>
  ```

  If `ic10` is not on `PATH`, replace it in the direct commands with the
  executable selected by `STATIONEERS_IC10_CLI` (for example,
  `"$STATIONEERS_IC10_CLI" check path/to/name.script`). The repository hook can
  also locate a unique CLI in a VS Code extension directory. If the CLI or
  another required tool is unavailable, report the blocker rather than
  claiming validation passed.
- Verify that the program can be built for in-game use within the Toolkit's
  limits. If an optimized build removes lines or changes branch addresses,
  verify the actual build output and test it where possible; do not bypass
  unsafe-branch diagnostics. Document any necessary optimization setting.
- Review the resulting package and references, check for accidental changes,
  and report the migration, tests run, and any unverified in-game behavior.
