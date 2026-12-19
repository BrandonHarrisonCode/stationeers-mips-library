# Thermostat

This controller switches a cooler and heater according to a gas sensor's
temperature. It does not change either device's lock setting, so unlock them
manually if needed.

## Setup and operation

Install the IC10 program in a circuit housing and connect it to the sensor and
actuators on a powered data network. Configure the housing pins as follows:

| Pin | Device |
| --- | --- |
| d0 | Gas sensor |
| d1 | Wall cooler (optional) |
| d2 | Wall heater (optional) |
| d3 | Logic dial (optional) |

Set up the cooler's gas connection as required by the device. Place the sensor
where it can measure the atmosphere you want to control. Turn on the housing.

With a dial, set the desired temperature in Celsius. The cooler turns on at or
above the setpoint plus 2 C and stays on until the temperature falls to the
setpoint. The heater turns on at or below the setpoint minus 2 C and stays on
until the temperature rises to the setpoint. An inactive device stays off
between its start threshold and the setpoint.

Without a dial, cooling starts at 298.15 K (25 C), heating starts at 293.15 K
(20 C), and both stop at the midpoint, 295.65 K (22.5 C). The controller
uses the devices' current on/off states, including after a restart.

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check atmospherics/thermostat.script
ic10 test atmospherics/thermostat.script/tests
```

`tests/thermostat.ictest` uses `tests/simulation.icsim`, which connects a sensor,
cooler, heater, and dial. It checks that lock settings remain unchanged, cooling
and heating activate at the temperature limits, remain on until the setpoint,
stay off until the limits are reached again, and respond to dial changes.

`tests/thermostat-no-dial.ictest` uses `tests/simulation-no-dial.icsim`, which
omits the dial. It checks the default start limits and midpoint shutoff.
