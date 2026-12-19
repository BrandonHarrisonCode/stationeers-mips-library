# Grow light timer

This IC10 program switches all grow lights on its data network on and off on a
repeating timer. It does not control other light types or grow lights on
separate data networks.

## Setup and operation

Install `grow_light.ic10` in a powered circuit housing. Connect the housing and
the grow lights to the same data network and supply power to each device. No
device pins or special names are required: the program controls every
`StructureGrowLight` on the housing's network.

The timer turns the lights on for 1,500 IC ticks and off for 900 ticks, then
repeats. At two ticks per second, that is 12.5 minutes on and 7.5 minutes off.
It is a fixed timer, not a daylight sensor or a planet-synchronized clock.
`TicksLightPerDay` and `TicksPerDay` at the top of the program can be changed
to adjust the schedule.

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
selection, the light-to-dark boundary, the saved counter's daily wrap, and
startup with unusual saved settings after a simulated restart. The restart
cases initialize the saved setting directly; they do not simulate electrical
power loss or establish what setting the game preserves during an outage.
The simulation also does not model actual plant growth or real-time scheduling.
