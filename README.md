# Stationeers IC10 Scripts

A collection of IC10 automation scripts for [Stationeers](https://store.steampowered.com/app/544550/Stationeers/), organized by in-game system.

Scripts that have been migrated to the package layout live in `*.script` directories with setup instructions, Stationeers Toolkit simulations (`.icsim`), and automated test suites (`.ictest`). Standalone `.ic10` files outside `*.script` directories are older scripts that have not yet been packaged.

## Packaged scripts

### Atmospherics

- [Active vent pipe filler](atmospherics/active_vent_pipe_filler.script/README.md) — runs an active vent inward to fill a pipe network up to a pressure limit while guarding against liquid pipe stress.
- [Atmosphere monitor](atmospherics/atmosphere_monitor.script/README.md) — displays room gas composition, temperature, and pressure with colored LEDs and a hash alarm display.
- [Filtration unit controller](atmospherics/filtration/filtration_unit.script/README.md) — runs inside a filtration machine's IC slot and controls operation from the installed filters' input-gas ratios.
- [Gas supply (CO2 and N2)](atmospherics/gas_supply.script/README.md) — maintains room CO2 or N2 concentration from a supply pipe with pressure and temperature guards.
- [Storm warning](atmospherics/storm_warning.script/README.md) — warns about an approaching weather event with enrolled klaxons, flashing lights, mute buttons, and countdown displays.
- [Thermostat](atmospherics/thermostat.script/README.md) — switches coolers and heaters based on a gas sensor's temperature and an optional dial setpoint.

### Furnace

- [Advanced furnace controller](furnace/advanced_furnace_controller.script/README.md) — pairs the recipe-window selector with the three-pump advanced furnace controller.
- [Fuel mixer](furnace/fuel_mixer.script/README.md) — identifies fuel and oxidizer inputs, adjusts the gas mixer ratio for input temperatures, and controls flow based on input/output pressure.

### Lights

- [Grow light timer](lights/grow_light.script/README.md) — cycles all grow lights on the data network on and off on a repeating timer.
- [Night light controller](lights/night_light.script/README.md) — controls multiple rooms by matching lights to occupancy sensors by name, with optional daylight control.

### Trading

- [Trader tracker](trading/tracker.script/README.md) — scans for trader signals with a satellite dish, tracks them, and starts interrogation once sufficient power reaches the trader.

### Workshop

- [Centrifuge controllers](workshop/centrifuge.script/README.md) — separate controllers for electric and combustion centrifuges that manage processing, wind-down, and capacity-triggered unloading.

## Directory layout

- `airlock/` — airlock control and warning light scripts
- `atmospherics/` — gas supply, filtration, cooling/heating, monitoring, and combustion scripts
- `consoles/` — console display scripts
- `furnace/` — furnace control and fuel mixing scripts
- `lights/` — lighting automation scripts
- `power/` — solar tracking and generator coolant scripts
- `trading/` — trader tracking scripts
- `utility/` — general-purpose helper scripts
- `Vulcan/` — Vulcan-specific coolant and Stirling engine scripts
- `workshop/` — printer stacker and centrifuge scripts
- `tools/` — CI and pre-commit helper scripts for testing changed `.script` packages
- Root `*.ic10` files (`basketball.ic10`, `elevator.ic10`, `hardsuit.ic10`) — standalone utility scripts

## Using a script

For any `.script` package, open its `README.md` for:

- required hardware connections and circuit housing pin assignments (`d0`–`d5`),
- operating instructions and behavior, and
- user-configurable constants (placed in the configuration box at the top of the `.ic10` file).

## Development and testing

Packaged scripts are validated and tested with the [Stationeers Toolkit](https://github.com/ShaneYu/stationeers-vscode-extension) CLI (`ic10`; CI uses v0.5.2) and [prek](https://github.com/j178/prek).

### Running checks on a package

```sh
ic10 check path/to/name.script
ic10 test path/to/name.script/tests
```

### Pre-commit hooks

Install `prek` and the Git hook:

```sh
uv tool install prek
prek install
```

Run all configured checks on local changes:

```sh
prek run
```

If `ic10` is not on your `PATH` (and not found in a VS Code extension directory), set `STATIONEERS_IC10_CLI` to the `ic10` executable path. To run the change-detection self-tests:

```sh
bash tools/test-changed-ic10-tests.sh
```

See [AGENTS.md](AGENTS.md) for package conventions, configuration box formatting rules, and CI details.
