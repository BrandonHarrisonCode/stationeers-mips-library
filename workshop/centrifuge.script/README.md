# Centrifuge controllers

These are separate controllers for one electric or one combustion centrifuge.
Both prioritize unloading a full centrifuge. Otherwise, they process while the
input slot is occupied and wind down when it is empty. If input arrives during
wind-down or non-capacity unloading, processing resumes; a capacity-triggered
unload completes before processing resumes. The capacity-unload state is held in
the IC's registers, so restarting the IC during unloading makes it re-evaluate
the current input and output rather than remember the earlier full condition.

## Electric centrifuge

Install `electric.ic10` in a powered circuit housing. Connect the centrifuge to
the housing's data network and assign it to pin d0. Connect input and output
chutes. The housing must remain powered while the centrifuge is switched off.

The script switches the centrifuge off and opens it to eject processed ore.
It closes the centrifuge when `Reagents` falls below 1 gram, leaving any
unejectable residue for a later cycle, and starts another cycle if input
remains. `Capacity` defaults to 400 and can be edited in the program. The
electric centrifuge does not expose RPM to IC10; as requested, this controller
opens it immediately after switching it off.

## Combustion centrifuge: experimental

Install `combustion.ic10` in the combustion centrifuge's own IC10 socket.
Connect input and output chutes, fuel and exhaust pipes, and power. Turn the
centrifuge on manually and leave it on: its embedded IC cannot run when it is
off. The script addresses the centrifuge as `db`; no pins are required.

**Use only under supervision in a test world.** Fuel, residual heat, 10% throttle
steps and response delays can cause stress even when the controller requests a
safe RPM change. This script cannot guarantee stress stays below 100%, and a
stressed centrifuge can enter a runaway state. Monitor RPM, stress, temperature,
and fuel; be prepared to stop and recover it manually. The simulation tests do
not model combustion, friction, stress, or real chute physics.

The controller adjusts throttle to follow a conservative fraction of the
specified acceleration limit, using the opposite target to slow down. It
requests a zero combustion limiter setting (the machine's effective minimum is
3.65%). At `StressLimit` (80%) it attempts to hold RPM until stress falls to
`StressRecovery` (40%), then re-evaluates the input and capacity. Those are
configurable safeguards, not guarantees. At zero RPM it opens the centrifuge until
`Reagents` falls below 1 gram, leaving any residue for a later cycle, then
starts the next cycle when input is present. `Capacity` defaults to 3000.

## Tests

With the Stationeers Toolkit CLI available as `ic10`, run from the repository
root:

```sh
ic10 check workshop/centrifuge.script
ic10 test workshop/centrifuge.script/tests
```

`tests/electric.ictest` uses `tests/electric.icsim` to check idle, processing,
capacity, and ejection transitions for the pinned electric centrifuge.
`tests/combustion.ictest` uses `tests/combustion.icsim` to check the embedded
controller's transitions, RPM feedback, stress response, and ejection gating.
The tests supply device readings explicitly; they do not prove physical safety.
