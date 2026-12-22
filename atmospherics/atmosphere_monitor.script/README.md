# Atmosphere monitor

This board displays room gas composition, temperature, and pressure, with a
colored LED for each reading. The hash display identifies the highest-priority
gas alarm. These limits are monitoring targets, not a guarantee of breathable
air or protection from fire, pressure, or temperature.

## Setup

Install `atmosphere_monitor.ic10` in one IC housing. Connect the housing, a
room gas sensor, and the modular console display to the same powered data network.
Place the sensor in the atmosphere to monitor. Assign the housing pins:

| Pin | Device |
| --- | --- |
| d0 | Room gas sensor |
| d1 | Modular console display (`ModularDeviceConsole`) containing a Hash Display circuitboard |

Name the modular `ModularDeviceLEDdisplay2` displays `O2.%`, `CO2.%`,
`N2.%`, `Tox.%`, `T.%`, and `P.%`. Name the `ModularDeviceLightSmall` LEDs
`O2.LED`, `CO2.LED`, `N2.LED`, `Tox.LED`, `T.LED`, and `P.LED`, respectively.
The controller addresses these by type and exact name; avoid duplicate names.
The modular console display may be named `Atmospherics Status Panel`; select
the display itself on d1, rather than its circuitboard or the console frame.

Configure the hash display:

1. Turn on the housing, console, displays, and LEDs.
2. Use a screwdriver on the console display to enter configuration mode.
3. Select the monitor's IC housing as the input device, not the gas sensor.
4. Use the screwdriver again to exit configuration mode.

The controller sets the hash display circuitboard to gas mode, the gas displays
to numeric mode, `T.%` to Celsius, and `P.%` to pressure mode. Pressure is
converted from the sensor's kPa to Pa for the display's automatic unit prefix.
Keep the board and IC powered and connected.

## Operation

The gas displays show atmospheric percentages as numbers without a `%` suffix:
for example, `0.303` means 0.303%. Numeric mode can show more precision than
percent mode, though the visible digits depend on the display. `Tox.%` shows
the toxicant with the highest alarm severity; among toxicants of equal severity
it shows the highest percentage. An exact tie is resolved in this order: nitrous oxide,
methane, pollutant, hydrogen. Methane, pollutant, and hydrogen are included in
this group as specified monitoring hazards, not necessarily as toxic gases.

| Measurement | Green | Yellow | Red |
| --- | --- | --- | --- |
| Oxygen partial pressure | at least 20 kPa | 16 to below 20 kPa | below 16 kPa |
| CO2 and nitrogen, individually | at least 2% | 1% to below 2% | below 1% |
| Nitrous oxide partial pressure | below 1 kPa | 1 to 5 kPa inclusive | above 5 kPa |
| Methane and pollutant partial pressures, individually | below 0.1 kPa | 0.1 to below 0.5 kPa | at least 0.5 kPa |
| Hydrogen partial pressure | zero | above zero through 0.1 kPa | above 0.1 kPa |
| Total pressure | 50 to 100 kPa inclusive | 30 to below 50 or above 100 to 150 kPa | below 30 or above 150 kPa |
| Temperature | 20 to 30 C inclusive | 10 to below 20 or above 30 to 40 C | below 10 or above 40 C |

Red gas alarms take precedence over yellow. At equal severity the order is
toxicant, oxygen, CO2, nitrogen. If the toxicant wins, the hash display shows
the same gas represented by `Tox.%`. If every gas LED is green, the hash display
is blank: the controller writes `-1` to its housing's Setting to clear the hash
display. Temperature and pressure have their own LEDs and do not appear on the
gas hash display.

If the sensor pin is disconnected or a reading is NaN, the controller clears
the hash display and turns `Tox.LED` red to indicate an unknown atmosphere.
Other values and LEDs can retain their previous states until readings recover.
If the sensor, IC, console, displays, or network lose power, the board cannot
reliably indicate a fault. Check the sensor and equipment separately.

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check atmospherics/atmosphere_monitor.script
ic10 test atmospherics/atmosphere_monitor.script/tests
```

`tests/monitor.ictest` uses `tests/simulation.icsim` to check gas threshold
boundaries, alarm priority, hash-display mode, and recovery. The simulation uses
a wired console stand-in: Toolkit 0.5.2 does not expose network connections for
modular devices, so it cannot exercise the modular displays or LEDs. Verify
their setup and behavior in game. `tests/missing-sensor.ictest` uses
`tests/simulation-missing-sensor.icsim` to check that a missing sensor clears a
stale gas indication.
