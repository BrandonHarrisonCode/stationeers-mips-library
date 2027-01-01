# Multi-room night light controller

One IC10 controls multiple rooms independently. A room lights up when any
occupancy sensor with its name detects a player. The lights turn off when the
last player leaves or no matching sensor is visible. An optional daylight
sensor can limit all rooms to nighttime.

## Setup and operation

1. Install `night_light.ic10` in a powered circuit housing. Connect the housing,
   sensors and lights to the same data network.
2. Place an occupancy sensor in each room. Give the sensor and every light
   it should control the same exact name, such as `Workshop Lights`. Use a different
   name for each independent group. Leave room sensors off the housing pins.
3. Edit the list at the top of the script. Replace the sample names with
   yours and add one line per additional room. For example, to add Habitation,
   put this line after the Electrical Room Lights entry and reload the chip.

   ```ic10
   push HASH("Habitation Lights")
   ```

4. For nighttime operation, assign a daylight sensor to `d0`. Its
   `Activate` value must be zero for lights to turn on. Leave `d0` unset for
   occupancy control at any time of day.
5. Set `UseNightLight` to `0` if you only want the listed rooms. The default
   of `1` also controls the original `Night Light` group as described below.

The chip scans the list repeatedly. More rooms can take more ticks per scan.
You can add or replace lights and sensors in a listed room without editing
the script. Unlisted room names are ignored.

### Original Night Light group

With `UseNightLight` enabled, lights named `Night Light` follow the same
daylight rule. Assign an occupancy sensor to `d1` to require a player for
this group only. With both pins unset, this group stays on. Keep `Night Light`
out of the room list while this option is enabled to avoid conflicting writes.

## Supported lights

The controller supports wall lights,
diodes, long lights (including angled and wide variants), diode slides, battery
wall lights, and round lights (including angled and small variants). It also
supports `StructureGlowLight`, `StructureGlowLight2`, and
`StructureGlowLightSmall` from the Flood Light mod.

## Tests

Run these commands from the repository root with the Stationeers Toolkit CLI.

```sh
ic10 check lights/night_light.script
ic10 test lights/night_light.script/tests
```

`tests/night_light.ictest` uses `tests/simulation.icsim` to verify daylight-only
operation, switching all ten vanilla light types at day/night transitions, and
that a light with a different name, an unsupported type, or a matching light
on another network is not controlled.

`tests/occupancy_only.ictest` uses
`tests/simulation-occupancy-only.icsim` to verify that occupancy alone turns
lights on while occupied and off while vacant. It also checks two Workshop sensors,
multiple fixtures, independent Greenhouse control and an unlisted `Storage` group (distinct from `Storage Lights`).

`tests/night_and_occupancy.ictest`
uses `tests/simulation-night-and-occupancy.icsim` to verify that with both
sensors connected, lights turn on only when both conditions are true. It also
checks daylight changes for Workshop and a missing Greenhouse sensor.

The simulations drive sensor `Activate` values directly; they do not model
daylight, player detection, the physical sensors, or actual in-game electrical
behavior. Toolkit 0.5.2 does not recognize the Flood Light mod's glow-light
prefabs, so the three modded types are not covered by these fixtures; they
require the mod in game.
