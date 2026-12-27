# Gas supply (CO2 and N2)

This package contains two room gas-supply controllers:

- `co2_supply.ic10`: supplies Carbon Dioxide (`RatioCarbonDioxide`) from a supply pipe to a room.
- `n2_supply.ic10`: supplies Nitrogen (`RatioNitrogen`) from a supply pipe to a room.

Both controllers share the same default thresholds and control logic. Each starts
requesting gas at or below 2% (`StartRatio`) and stops at or above 3%
(`StopRatio`), retaining its previous request between those levels. The vent
runs only while gas is requested, the pipe analyzer reports both a positive
target-gas fraction and positive pressure, and the room/pipe temperature check
passes.

## Setup and operation

Install the desired program in a circuit housing and connect it, the gas sensor,
the pipe analyzer, the active vent, and a status LED to a powered data network.
Assign the housing pins:

| Pin | Device |
| --- | --- |
| d0 | Gas sensor in the room |
| d1 | Pipe analyzer on the supply pipe |
| d2 | Active vent connected to that pipe and facing the room |
| d3 | Status LED (optional) |

Edit the configuration box at the top of the script if you want different
ratios, pressure limits, or temperature bounds.

Turn on the pipe analyzer and housing. The controller sets the vent to outward
mode and sets its external pressure limit to `MaxRoomPressure` (100 kPa by
default). It leaves the vent on continuously while gas is requested, available,
and temperature-safe; it does not pulse or set a flow rate. The vent itself
stops flowing at its external pressure limit.

### Temperature guard

The controller compares the room temperature (`RoomSensor Temperature`) against
`MinRoomTemperature` (293.15 K / 20 C), `MaxRoomTemperature` (303.15 K / 30 C),
and the supply pipe temperature (`PipeAnalyzer Temperature`):

- **Minimum temperature check:** passes when the room is strictly above
  `MinRoomTemperature`, or when the supply pipe is strictly warmer than the room.
  For example, if the room is at 20 C, gas above 20 C is allowed while gas at
  or below 20 C is blocked.
- **Maximum temperature check:** passes when the room is strictly below
  `MaxRoomTemperature`, or when the supply pipe is strictly cooler than the room.
  For example, if the room is at 30 C, gas below 30 C is allowed while gas at
  or above 30 C is blocked.

Both checks must pass to run the vent. If either temperature reading is invalid
(`NaN`), both checks fail safe and keep the vent off. When blocked by
temperature, the controller retains its demand request and resumes once
temperature conditions allow and gas is still needed and available.

### Missing inputs and alarms

On startup, no gas is requested until the room reaches `StartRatio` or less. If
the pipe supply is unavailable, the controller turns the vent off but retains
the request, so it can resume when supply returns unless the room has reached
`StopRatio`. It turns the vent off if either sensor pin is missing and clears the
request if the room sensor is missing or its reading is invalid.

The LED blinks red when the analyzer reports no target gas or no pipe pressure,
even when the room does not currently request gas. It also blinks when the
target gas ratio is below `PressureAlarmRatio` (1%) and the room sensor reads at
least `MaxRoomPressure` (100 kPa), where the vent's pressure limit can prevent
flow. At or above `PressureAlarmRatio`, pressure alone does not raise an alarm.
The LED is turned off when neither alarm applies. Temperature blocks and missing
sensors are not themselves LED alarms.

The vent releases the **entire pipe mixture**, not just the target gas. Control
supply composition separately, and monitor room pressure, temperature, and gas
composition. Adjust `StartRatio`, `StopRatio`, and `PressureAlarmRatio` to match
the atmosphere you want (for example, higher ratios for bulk N2).

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check atmospherics/gas_supply.script
ic10 test atmospherics/gas_supply.script/tests
```

- `tests/co2_supply.ictest` uses `tests/simulation.icsim` to verify
  `co2_supply.ic10` hysteresis, continuous operation, outward mode, the pressure
  setting, min/max temperature and pipe-vs-room temperature guards, supply loss
  and return, and LED alarms and shutoff.
- `tests/n2_supply.ictest` uses `tests/simulation-n2.icsim` to verify the same
  behaviors for `n2_supply.ic10` using `RatioNitrogen`.
- `tests/missing-inputs.ictest` uses `tests/simulation-missing-inputs.icsim` to
  verify that a missing room sensor or pipe analyzer turns the vent and LED off
  for both controllers when no alarm is active.
