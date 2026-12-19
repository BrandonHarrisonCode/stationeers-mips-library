# Trader tracker

This IC10 program searches for trader signals with a satellite dish, adjusts the
dish to improve its aim, and starts interrogation when enough power reaches the
trader. It uses an LED to show its current activity and increments the circuit
housing's `Setting` after each successful interrogation.

## Setup

Build `tracker.ic10` as described below, then install the build output in a
powered circuit housing. Connect a satellite dish and an LED to the housing's
data network, and provide power to each device. Configure the housing pins:

| Pin | Device |
| --- | --- |
| d0 | Satellite dish |
| d1 | LED |

Both devices are required. The simulation uses a medium satellite dish and a
standard LED. Configure the dish's power setting for your installation before
starting the controller. To trade after a contact is established, set up the
separate communications computer, landing pad, and vending equipment required
by the game.

## Operation

Turn on the housing to start the search. The controller turns the dish on,
scans horizontally in 30-degree steps and vertically in 15-degree steps, and
waits five seconds at each search position. It ignores signals whose
interrogation progress is already positive.

When it finds a signal, it filters to that trader and adjusts the dish. It
starts interrogation when the watts reaching the contact exceed the minimum
required. If the required minimum exceeds the dish's configured setting, or a
trader leaves during tracking or interrogation, it reports failure and resumes
searching. The housing's `Setting` counts successful interrogations; it is not
reset by this script.

| LED color | Meaning |
| --- | --- |
| White | Searching |
| Orange | Adjusting horizontally |
| Yellow | Adjusting vertically |
| Green, blinking | Interrogation in progress |
| Blue | Interrogation succeeded |
| Red | Tracking or interrogation failed |

The script uses numeric equivalents for the game's `Color.*` constants because
Stationeers Toolkit 0.5.2 rejects those enum names. Color names are retained as
comments next to the instructions.

The source exceeds the game's 128-line limit. Set Stationeers Toolkit's
`ic10.build.optimization` setting to `compact` and build `tracker.ic10`, or run
this command from the repository root:

```sh
ic10 build trading/tracker.script/tracker.ic10 -O compact --stdout --no-sidecars
```

Paste the resulting build output into the IC, rather than the documented source.

## Tests and simulation

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check trading/tracker.script
ic10 test trading/tracker.script/tests
```

`tests/simulation.icsim` connects one IC housing, a medium satellite dish, and
an LED. The dish is passive in Toolkit's simulator: tests explicitly provide
signal strength, contact power, trader presence, and interrogation progress.
They do not simulate actual trader movement, dish physics, power delivery, or
an in-game trade.

`tests/tracker.ictest` verifies:

- searching without a signal, including wrapping the vertical scan;
- skipping a signal that has already been interrogated;
- selecting a reachable trader, starting interrogation, and counting success;
- reporting insufficient configured power and a trader leaving during interrogation;
- moving on both axes when signal tracking improves and reversing horizontal
  or vertical direction when it does not.
