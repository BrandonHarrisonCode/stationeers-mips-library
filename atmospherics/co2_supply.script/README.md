# CO2 supply

This controller adds gas from a CO2 supply pipe to a room. It starts requesting
CO2 at or below 2% and stops at or above 3%. Between those levels it retains
its previous request. The vent runs only while CO2 is requested and the pipe
analyzer reports both a positive CO2 fraction and positive pressure.
The vent also stays off when the room reaches 30 C.

## Setup and operation

Install the program in a circuit housing and connect it, the gas sensor, the
pipe analyzer, the active vent, and a status LED to a powered data network.
Assign the housing pins:

| Pin | Device |
| --- | --- |
| d0 | Gas sensor in the room |
| d1 | Pipe analyzer on the CO2 supply pipe |
| d2 | Active vent connected to that pipe and facing the room |
| d3 | Status LED (optional) |

Turn on the pipe analyzer and housing. The controller sets the vent to outward
mode and sets its external pressure limit to 100 kPa, the upper green limit on
the atmosphere monitor. It leaves the vent on
continuously while CO2 is requested and available and the room is below 30 C;
it does not pulse or set a flow rate. The vent itself stops flowing at its
external pressure limit.

On startup, no CO2 is requested until the room reaches 2% or less. If the pipe
supply is unavailable, the controller turns the vent off but retains the
request, so it can resume when supply returns unless the room has reached 3%.
At or above 30 C, or if the room temperature reading is invalid, it turns the
vent off even when CO2 is needed. It retains the request and resumes below 30 C
if CO2 is still needed and available. This is a room-temperature cutoff, not a
limit on the temperature of the incoming gas, and it cannot prevent overshoot
between readings.
It turns the vent off if either sensor pin is missing and clears the request
if the room sensor is missing or its reading is invalid. The vent must remain
connected for the controller to control it. If the controller loses power or
stops running, it cannot turn the vent off.

The LED blinks red when the analyzer reports no CO2 or no pipe pressure, even
when the room does not currently request CO2. It also blinks when CO2 is
below 1% and the room sensor reads at least 100 kPa, where the vent's pressure
limit can prevent flow. At exactly 1% or higher, pressure alone does not raise
an alarm. The LED is turned off when neither alarm applies. The temperature
cutoff and missing sensors are not themselves LED alarms;
if the LED or controller loses power or disconnects, its status cannot be
controlled. Place the sensor in the same room as the vent so its pressure
reading represents the vent's surroundings.

The vent releases the **entire pipe mixture**, not just CO2. Control supply
composition and temperature separately, and monitor room pressure, temperature,
and gas composition. The controller allows supply below 50 kPa and below 20 C
so the room can recover. Its existing 30 C cutoff is already within the
atmosphere monitor's green range.

The 100 kPa limit and temperature cutoff cannot guarantee that all monitor LEDs
stay green: gas mixing, nitrogen dilution, external equipment, and delays
between readings can change conditions or cause overshoot. The controller does
not check incoming gas temperature or purity. The thresholds are fractions of
the room atmosphere, not CO2 partial-pressure targets; check that they are
suitable for the room's pressure and occupants.

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check atmospherics/co2_supply.script
ic10 test atmospherics/co2_supply.script/tests
```

`tests/co2_supply.ictest` uses `tests/simulation.icsim` to check hysteresis,
continuous operation, outward mode, the pressure setting, the temperature
cutoff and recovery, supply loss and return, and LED alarms and shutoff. The
pressure alarm tests include the 1% and 100 kPa boundaries. The simulation tests
the settings, not physical pressure or heat-transfer behavior.
`tests/missing-inputs.ictest` uses `tests/simulation-missing-inputs.icsim` to
check that a missing room sensor or pipe analyzer turns its vent and LED off
when no alarm is active.
