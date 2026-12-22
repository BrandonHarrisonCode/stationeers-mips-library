# Filtration unit controller

This controller runs directly in a filtration machine's IC housing slot. It
reads both installed gas filters and uses their input-gas ratios to control
the machine. It references only the machine itself (`db`).

## Setup and operation

Install the IC10 unit in the filtration machine's own housing slot. Connect
the machine to power, data, and its input, filtered-output, and
unfiltered-output gas networks. Install a supported filter in either or both
slots; they may be different types. No pins or external devices are required.
The program sets `db On` to 1 at startup and continuously updates `db Mode`.

The filtered outlet contains gases captured by the filters and is read as
`PressureOutput`. The unfiltered outlet carries the remaining gases and is
read as `PressureOutput2`. This mapping is described in the community
[filtration machine documentation](https://github.com/FlorpyDorpinator/StationpediaAscendedWorkspace/blob/e06a1e7420a1a6763f0359e71595945a697008ee/StationpediaAscended/logic-documentation/wiki/devices/filtration-machine.md).

The controller recognizes these filter families in their regular, medium,
and heavy cartridge variants. Infinite/catalytic variants are intentionally
not recognized because they are not normally produced in a standard game:

- Carbon dioxide, hydrochloric acid, helium, hydrazine, hydrogen, nitrogen,
  nitrous oxide, oxygen, ozone, pollutant, polluted water, silanol, methane,
  and water.
- The methane filter's prefab is named `Volatiles`; it selects
  `RatioMethaneInput`.

The Toolkit reference has no corresponding gas-ratio input for Alcohol or
Salt filters, so those filters are not mapped. An empty or unrecognized slot
contributes no gas ratio; a recognized filter in the other slot still works.
When neither slot is recognized, normal ratio-based filtering remains off.
The high-input-pressure override can still turn filtering on when filters are
unrecognized or both slots are empty. The controller does not check the
remaining cartridge quantity.

## Configuration

The five `define` values near the top of `filtration_unit.ic10` control the
normal filtering thresholds and pressure override:

| Variable | Default | Description |
| --- | ---: | --- |
| `MaxFilteredOutputPressure` | 8,000 kPa | Filtered output pressure must be strictly below this value. At or above it, filtering is always disabled. |
| `MaxUnfilteredOutputPressure` | 8,000 kPa | Unfiltered output pressure must be strictly below this value. At or above it, filtering is always disabled. |
| `MaxInputTemperature` | 425 K | Normal ratio-based filtering requires input temperature strictly below this value. Keep-input-empty mode and the high-input-pressure override bypass this limit. |
| `MinRatio` | 0.0 | With zero or positive values, normal filtering requires at least one recognized filter's gas input ratio to be strictly greater than this value. For example, `0.01` is 1%. Set it negative (such as `-1`) to enable keep-input-empty mode. |
| `InputSafetyPressure` | 60,000 kPa | Input pressure strictly above this value requests filtering regardless of filter slots, selected ratios, or input temperature. |

The configuration box shows recommended value ranges; the script does not
validate them. A `MinRatio` of 1 is allowed but cannot be exceeded by a
valid fractional gas ratio, so normal ratio-based filtering will not start.

There is no cold-temperature safeguard: low temperature alone does not
request filtering.

With `MinRatio` negative, keep-input-empty mode requests filtering whenever
input pressure is above zero, regardless of filter slots, gas ratios, or input
temperature. Both output-pressure limits still apply. The mode controls the
machine, but does not guarantee that the input pipe empties: actual flow
depends on the machine and its connected networks.

## When filtering is enabled

The script sets `db On` to 1 at startup and does not turn it off.
`db Mode` controls whether the filtration unit filters. The output-pressure
interlocks take priority; below both limits, high input pressure overrides
the filter-slot, ratio, and temperature checks:

| Conditions | Otherwise | `db Mode` |
| --- | --- | ---: |
| Either output is at or above its limit | Any input conditions or filter slots | 0 |
| Both outputs are below their limits | Input pressure is above `InputSafetyPressure`, regardless of filter slots | 1 |
| Both outputs are below their limits | `MinRatio` is negative and input pressure is above zero | 1 |
| Both outputs are below their limits | `MinRatio` is negative, input pressure is at or below zero, and input pressure is at or below `InputSafetyPressure` | 0 |
| Both outputs are below their limits | `MinRatio` is nonnegative, input pressure is at or below `InputSafetyPressure` and both filter slots are empty | 0 |
| Both outputs are below their limits | `MinRatio` is nonnegative, input pressure is at or below `InputSafetyPressure`, at least one slot is occupied, temperature is below `MaxInputTemperature`, and either recognized filter's gas ratio is above `MinRatio` | 1 |
| Both outputs are below their limits | No previous condition applies (including when neither slot is recognized) | 0 |

The configured comparisons are strict at their limits: either output pressure
equal to its 8,000 kPa default blocks filtering, input pressure equal to
60,000 kPa does not trigger the override, temperature equal to 425 K does not
qualify for normal filtering, and a ratio equal to `MinRatio` does not qualify.

## Build and tests

Build without optimization to preserve the source instruction layout, then
copy the emitted program into the filtration machine's IC housing slot:

```sh
ic10 build atmospherics/filtration/filtration_unit.script/filtration_unit.ic10 \
  -O none --stdout
```

The source fits the 128-line, 90-character-per-line, and 4,096-byte in-game
limits. Recheck all three limits after editing configuration or code. Internal
filter labels are shortened to leave room for the configuration box.

Run the package checks and tests from the repository root:

```sh
ic10 check atmospherics/filtration/filtration_unit.script
ic10 test atmospherics/filtration/filtration_unit.script/tests
```

`tests/filtration_unit.ictest` uses `tests/simulation.icsim` to verify all 14
supported gas-family mappings, oxygen cartridge variants, mixed and single
filters in both slots, both slots empty at normal and high input pressure,
unsupported filter fallback, the absence of a cold-only override, the 425 K
boundary, high-input-pressure override, and both output-pressure interlocks.

The Toolkit test format does not override IC10 `define` values. Run the
additional configuration test separately to verify negative and positive
`MinRatio` values against temporary copies of the program:

```sh
python3 atmospherics/filtration/filtration_unit.script/tests/test_keep_input_empty.py
```

Set `STATIONEERS_IC10_CLI` to the Toolkit executable if `ic10` is not on
`PATH`. This additional test is not run by the package pre-commit hook.

The simulation sets logic inputs, slot occupancy, and prefab hashes directly.
It does not model gas mixing, cartridge consumption, or physical pipe
behavior; passing tests only verifies the controller's logic against those
explicitly supplied inputs.
