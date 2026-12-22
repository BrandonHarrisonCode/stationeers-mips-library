# Night light controller

This program turns supported lights named `Night Light` on when it is night
and a player is present, using either or both sensors. It supports wall lights,
diodes, long lights (including angled and wide variants), diode slides, battery
wall lights, and round lights (including angled and small variants). It also
supports `StructureGlowLight`, `StructureGlowLight2`, and
`StructureGlowLightSmall` from the Flood Light mod.

## Setup and operation

Install `night_light.ic10` in a powered circuit housing. Optionally connect a
daylight sensor to `d0` and an Occupancy Sensor to `d1`. Connect the housing and
the lights to the same data network, and name each light to control exactly
`Night Light`. The program matches both the light's device type and its name,
so other names and unsupported light types are left alone.

The program checks the sensors and updates the lights once per IC10 loop. The
daylight sensor's `Activate` value of `0` means night. The Occupancy Sensor's
`Activate` value is nonzero when a player is in the same room. When both
sensors are connected, both conditions must be true: it must be night and a
player must be present. An unconnected sensor is ignored, so daylight-only
operation remains unchanged and occupancy-only operation turns lights on
while a player is present. If neither sensor is connected, neither condition
restricts the lights and they stay on. The Occupancy Sensor must be placed in a
room. There are no user-configurable settings.

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check lights/night_light.script
ic10 test lights/night_light.script/tests
```

`tests/night_light.ictest` uses `tests/simulation.icsim` to verify daylight-only
operation, switching all ten vanilla light types at day/night transitions, and
that a light with a different name, an unsupported type, or a matching light
on another network is not controlled. `tests/occupancy_only.ictest` uses
`tests/simulation-occupancy-only.icsim` to verify that occupancy alone turns
lights on while occupied and off while vacant. `tests/night_and_occupancy.ictest`
uses `tests/simulation-night-and-occupancy.icsim` to verify that with both
sensors connected, lights turn on only when both conditions are true.

The simulations drive sensor `Activate` values directly; they do not model
daylight, player detection, the physical sensors, or actual in-game electrical
behavior. Toolkit 0.5.2 does not recognize the Flood Light mod's glow-light
prefabs, so the three modded types are not covered by these fixtures; they
require the mod in game.
