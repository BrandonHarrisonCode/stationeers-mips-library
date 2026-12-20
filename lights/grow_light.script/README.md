# Grow light timer

This IC10 program switches all grow lights on its data network on and off on a
repeating timer. It does not control other light types or grow lights on
separate data networks.

## Setup and operation

Install `grow_light.ic10` in a powered circuit housing. Connect the housing and
the grow lights to the same data network and supply power to each device. No
device pins or special names are required: the program controls every
`StructureGrowLight` on the housing's network.

Set `LightMinutesPerDay` at the top of the program to the plant's required
minutes of effective light per 20-minute cycle. Wheat and soybeans need 10
minutes. The script compensates for the assumed 80% grow-light intensity:
`light ticks = minutes * 60 seconds * 2 ticks / 0.8`.

The configuration comments group example plants by their baseline requirements
from the [Stationeers Community Wiki](https://stationeers-wiki.com/Grow_light_automation).
For 8 minutes 20 seconds, enter `8.334` minutes (rounded up). Check the plant
analyzer for the needs of your plants, including darkness.

The default 10 minutes produces 1,500 ticks on and 900 ticks off: at two ticks
per second, 12.5 minutes on and 7.5 minutes off. This is a fixed timer, not a
daylight sensor or a planet-synchronized clock. Other light sources can affect
the plants independently of this timer.

With the default cycle, use values from 0 to 16 minutes: at 16 minutes the grow
lights stay on for the whole cycle, while larger values cannot be achieved with
an 80% light alone. Plants may also need darkness; check their needs before
choosing a setting. `TicksPerDay` sets the cycle length and defaults to 2,400
ticks.

The circuit housing's `Setting` stores the tick counter. A fresh setting of 0
starts the light period; an existing setting resumes the corresponding point
in the cycle. Changing the setting changes the timer position. The counter
advances only while the program runs. Values outside the cycle are wrapped
modulo `TicksPerDay` (2,400 by default); fractional settings retain their
fractional part.

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check lights/grow_light.script
ic10 test lights/grow_light.script/tests
```

`tests/grow_light.ictest` uses `tests/simulation.icsim` with two connected grow
lights, an isolated grow light, and a wall light. It checks network and device
selection, intensity compensation, the light-to-dark boundary, the saved
counter's daily wrap, and startup with unusual saved settings after a simulated
restart. The restart cases initialize the saved setting directly; they do not
simulate electrical power loss or establish what setting the game preserves
during an outage.
The simulation also does not model actual plant growth or real-time scheduling.
