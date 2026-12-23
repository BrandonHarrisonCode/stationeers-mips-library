# Active vent pipe filler

This controller runs an active vent inward to fill a connected pipe network.
It turns the vent off at or above a configured pipe-pressure limit, or when
liquid-related pipe stress is above a configured limit.

## Setup and operation

Install the program in a circuit housing on a powered data network. Connect and
assign the housing pins:

| Pin | Device |
| --- | --- |
| d0 | Active vent connected to the pipe network |
| d1 | Pipe analyzer (PAT) connected to the same network |

The controller sets the vent to inward mode, turns on and locks the pipe
analyzer, and updates the vent each IC10 tick. The vent remains on while the
analyzer reports pressure below `MaxPressure` and estimated stress no higher
than `MaxStress`. It turns off if the PAT is missing, a required reading is
invalid, or the stress calculation has a nonpositive denominator. If the
controller loses power or stops running, it cannot turn the vent off.

Edit `MaxPressure` and `MaxStress` near the top of the program. The default
pressure limit is 8000 kPa. The stress estimate is
`VolumeOfLiquid / (Volume + VolumeOfLiquid) * 5000`; the configured stress
limit is compared directly to this raw result. Therefore the default threshold
of 10 is 10 formula units, not a normalized 10% threshold.

The controller samples values once per IC10 tick, so pressure or stress can
overshoot between readings. This estimate and control loop do not guarantee
that the network will remain below either limit under all conditions.

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check atmospherics/active_vent_pipe_filler.script
ic10 test atmospherics/active_vent_pipe_filler.script/tests
```

`tests/active_vent_pipe_filler.ictest` uses `tests/simulation.icsim` to verify
inward mode, operation below both limits, shutdown at the pressure limit,
shutdown above the stress limit, behavior at the exact stress boundary, and
fail-safe shutdown when the stress denominator is zero.
`tests/missing-analyzer.ictest` uses
`tests/simulation-missing-analyzer.icsim` to verify that the vent turns off
when the PAT is missing. The simulations test controller decisions, not
physical pipe pressure or stress dynamics.
