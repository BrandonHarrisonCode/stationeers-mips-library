# Fuel mixer

This controller mixes methane or hydrogen fuel with oxygen, nitrous oxide, or
ozone. It identifies which input carries fuel and which carries oxidizer, sets
the gas mixer to the configured fuel fraction, adjusts for input temperatures,
and enables the mixer while the inputs are pressurized and the output remains
within its pressure and temperature checks.

Alcohol is not included because Toolkit 0.5.2 does not expose an
`RatioAlcohol` logic property for pipe analyzers.

## Hardware

Install `fuel_mixer.ic10` in a powered IC housing and connect the housing
to the following devices on its data network:

- `d0`: pipe analyzer on the mixer's first input
- `d1`: pipe analyzer on the mixer's second input
- `d2`: pipe analyzer on the mixed-fuel output
- `d3`: gas mixer

Connect one input to a pure fuel gas supply and the other to a pure oxidizer
supply. The controller selects one fuel and one oxidizer by their largest
measured ratios; it does not compensate for mixed or diluted supplies.
`InputMinPressure` defaults to 500 kPa; the mixer turns off when either input
pressure is at or below that threshold.

Set `OutputMaxPressure` in the script to the desired output pressure limit
(default 8000 kPa). The script enables the mixer only while the output pressure
is below this value. The housing's `Setting` is now used for status rather than
the pressure limit. The script locks the mixer on startup.

The supported ratios are:

| Fuel | Oxidizer | Fuel:oxidizer |
| --- | --- | --- |
| Methane | Oxygen | 2:1 |
| Methane | Nitrous oxide | 1:1 |
| Methane | Ozone | 3:2 |
| Hydrogen | Oxygen | 2:1 |
| Hydrogen | Nitrous oxide | 1:1 |
| Hydrogen | Ozone | 3:1 |

The program calculates the mixer setting from these ratios and applies the
legacy input-temperature adjustment. By default, `PreventCombustion` stops the
mixer if either the calculated mixture temperature or the measured output
temperature is at or above the threshold: 573.15 K for oxygen, 323.15 K for
nitrous oxide, and 423.15 K for ozone. Set `PreventCombustion` to 0 to bypass
temperature checks; pressure checks still apply.

The interlock is not a guarantee against combustion. It relies on measured and
calculated temperatures and cannot account for all physical conditions.
Verify the setup in-game and use it with supervision.

## Operation

Run the IC continuously. It yields before every pass and samples the two inputs
and output each pass. Either input may contain fuel or oxidizer. The program
does not add an input; it only controls the mixer setting and on state.

Read the numeric status from the IC housing's `Setting`:

| Code | Status |
| --- | --- |
| 0 | All script checks pass; the mixer is commanded on. |
| 1 | Input 1 pressure is at or below `InputMinPressure`. |
| 2 | Input 2 pressure is at or below `InputMinPressure`. |
| 3 | Calculated mixture temperature is at or above the combustion threshold. |
| 4 | Output temperature is at or above the combustion threshold. |
| 5 | Output pressure is at or above `OutputMaxPressure`. |

When multiple checks fail, the script reports one code, in this order: input 1,
input 2, output pressure, calculated mixture temperature, output temperature.
Temperature codes are suppressed when `PreventCombustion` is 0. Status 0 means
the script is commanding the mixer on, not that flow is guaranteed: power,
connections, gas supply, mixer function, and other in-game conditions still
matter. A missing or incorrect pin can stop the IC before it updates the status;
check the housing for errors and verify the pins if the value does not update.

The simulator explicitly supplies pressures, temperatures, and gas ratios. It
does not model pipe flow, gas condensation, combustion, or in-game temperature
transfer.

## Build and tests

The source fits the 128-line, 90-character-per-line, and 4,096-byte in-game
limits. To build without optimization and paste the output into the IC, run:

```sh
ic10 build furnace/fuel_mixer.script/fuel_mixer.ic10 -O none --stdout --no-sidecars
```

From the repository root, run:

```sh
ic10 check furnace/fuel_mixer.script
ic10 test furnace/fuel_mixer.script/tests
```

`tests/fuel_mixer.ictest` uses `tests/simulation.icsim` to verify pressure and
temperature status codes, priority, recovery, and the methane/hydrogen fuel
combinations with oxygen, nitrous oxide, and ozone, including reversed inputs and
the default temperature interlock. The fixture supplies an output pressure of
500 kPa; the script's configured limit is 8000 kPa.

To test `PreventCombustion` set to 0, run:

```sh
bash furnace/fuel_mixer.script/tests/test-prevent-combustion.sh
```

Set `STATIONEERS_IC10_CLI` to the Toolkit executable if `ic10` is not on
`PATH`. This additional test uses `tests/simulation.icsim` and a temporary copy
of the script; it is not run by the package pre-commit hook.
