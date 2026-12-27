# Storm warning

This controller monitors a weather station and warns when its next weather
event is within the configured lead time. It can operate with any combination
of named klaxons, mute buttons, lights, and countdown displays. Missing device
types or enrollment names are ignored by batch commands.

## Setup

Install `storm_warning.ic10` in a powered IC housing and connect the weather
station and housing to the same powered data network. Connect any optional
notification devices to that network as well. Assign housing pin `d0` to the
weather station. For a beacon, wire its power port to power and its data port
to the housing network, then select the beacon on pin `d1`. Leave `d1` unset
if you omit the beacon.

Enroll devices by setting their in-game names exactly as shown:

| Device | Name | Supported type |
| --- | --- | --- |
| Klaxon speaker | `Storm Warning Klaxon` | `StructureKlaxon` |
| Mute button | `Storm Warning Mute Button` | `ModularDeviceRoundButton`, `ModularDeviceSquareButton`, or `StructureLogicButton` |
| Flashing light | `Storm Warning Light` | `StructureFlashingLight` |
| Console LED display | `Storm Warning Countdown` | `StructureConsoleLED5`, `StructureConsoleLED1x2`, `StructureConsoleLED1x3`, `StructureConsoleLED1x2Back`, or `StructureConsoleLED1x2Side` |

Name as many devices of each supported type as needed. Multiple matching
devices are controlled by the batch commands. Displays are set to seconds mode
by the controller. Use a powered modular console with its round or square buttons switched on for color feedback.

The lead time is set by `WarningLeadTime` at the top of the program (default
3600 seconds, or one hour). Values from 1 to 3600 seconds are reasonable configuration
choices; the listed range is guidance and is not enforced by the script.

## Operation

The beacon turns on as soon as the station reports an incoming storm (mode 1),
stays on during the storm (mode 2), and turns off in clear weather (mode 0).
The countdown lead time and klaxon mute button do not affect it.

When `NextWeatherEventTime` is greater than zero and at or below the lead time,
the warning is active. The controller keeps each enrolled flashing light on for the whole warning so
the fixture runs its own flash cycle. The
countdown display shows the remaining seconds. Enrolled klaxons start each warning with two seconds of
`StormIncoming`, followed by 13 seconds of the looping `Alarm2` siren.
This 15-second cycle repeats until the warning ends or a player mutes it.
The controller corrects the power switch of any enrolled klaxon changed by hand.

Press an enrolled mute button once to silence the klaxons for the current
warning. The mute state clears when the warning ends, so the next warning can
sound again. Round and square modular buttons are red while a powered klaxon
can be muted and grey otherwise. Pressing a grey button has no effect. The
standard wall button also mutes the group, but has no writable color field.
Lights and countdown displays continue while muted.

When no event is within the lead time, the lights and klaxons turn off and the
display shows zero. If the weather station is disconnected or reports an
invalid time, the countdown, lights, and klaxons clear. Disconnecting the
weather station also turns off the beacon. The weather station and controller must
remain powered and connected for notifications to work.

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check atmospherics/storm_warning.script
ic10 test atmospherics/storm_warning.script/tests
```

`tests/storm_warning.ictest` uses `tests/simulation.icsim` to check that a
nearby weather event activates the batch-named notification devices, that a
far event clears them, and that the mute button silences the klaxon while the
visual warning remains active. The suite also checks the sound changes across
a full cycle, the restart after a warning clears, and that muting or clearing
the warning stops either sound. It checks that klaxons switched on or off by
hand return to the commanded state. The simulation includes two lights, two
klaxons, six countdown displays (covering all five console LED types), and one
mute button. It also has a pinned beacon for the clear, incoming, active, and
clear-again sequence. `tests/optional-devices.ictest`
uses `tests/simulation-no-notifiers.icsim` to check that every optional
notifier can be omitted. The suites check the button color the controller
selects (register r8), including when speakers lose power. Toolkit 0.5.2
does not model modular button network connections, so verify the button
face colors, light animation, and klaxon audio in game.
