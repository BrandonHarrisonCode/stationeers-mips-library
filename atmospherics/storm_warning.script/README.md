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
`UrgentTime` sets when the urgent alarm takes over (default: less than 30
seconds before the storm). `UrgentSound` is the klaxon mode it plays (default
`2`, `Alarm3`). Choose one of the numbered `Alarm` modes, which loop; the voice
modes may play only once.

## Operation

The beacon turns on as soon as the station reports an incoming storm (mode 1),
stays on during the storm (mode 2), and turns off in clear weather (mode 0).
The countdown lead time and klaxon mute button do not affect it.

The warning is active when a storm is within the lead time and stays active
until the storm ends. Throughout the warning, enrolled flashing lights stay on
and run their own flash cycle. The countdown display shows the seconds until the
storm, then zero while it is happening.

Klaxons sound in two stages:

1. **Approaching:** two seconds of `StormIncoming`, then 13 seconds of the
   looping `Alarm2` siren. This 15-second cycle repeats.
2. **Urgent:** a continuous `Alarm3` once the storm is less than 30 seconds away,
   lasting until the storm ends.

The controller resends each klaxon's sound and power switch every tick, so a
klaxon changed by hand or reconnected after an outage rejoins the alarm.

Press an enrolled mute button once to silence the klaxons for the current stage.
Muting the approaching stage does not carry over: the urgent alarm still sounds
at 30 seconds. Press again to silence it until the storm ends. The next warning
starts unmuted. Round and square modular buttons are red while a powered klaxon
can be muted and grey otherwise. Pressing a grey button has no effect. The
standard wall button also mutes the group, but has no writable color field.
Lights and countdown displays continue while muted.

When no storm is active or within the lead time, the lights and klaxons turn off
and the display shows zero. They also clear if the weather station is
disconnected, or loses power before a storm starts. Disconnecting the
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
hand, or that missed their sound while offline, return to the commanded state. Storm cases check the switch to the urgent
alarm, that it and the lights last until the storm ends, that the
urgent alarm overrides an earlier mute, that a second press lasts until the storm
ends but not into the next warning, and that an unpowered station raises no alarm. The simulation includes two lights, two
klaxons, six countdown displays (covering all five console LED types), and one
mute button. It also has a pinned beacon for the clear, incoming, active, and
clear-again sequence. `tests/optional-devices.ictest`
uses `tests/simulation-no-notifiers.icsim` to check that every optional
notifier can be omitted. The suites check the button color the controller
selects (register r8), including when speakers lose power. Toolkit 0.5.2
does not model modular button network connections, so verify the button
face colors, light animation, and klaxon audio in game.
