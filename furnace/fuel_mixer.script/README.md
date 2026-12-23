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

Set the IC's `Setting` property as the output pressure limit. The script enables
the mixer only while the output pressure is below this value. Lock the mixer;
the script locks it on startup and should not need a separate lock setting.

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

`tests/fuel_mixer.ictest` uses `tests/simulation.icsim` to verify low-input
pressure shutdown and the methane/hydrogen fuel combinations with oxygen,
nitrous oxide, and ozone, including reversed inputs and the default temperature
interlock. The test fixture supplies an output-pressure limit of 1000 kPa and an
output pressure of 500 kPa.

To test `PreventCombustion` set to 0, run:

```sh
bash furnace/fuel_mixer.script/tests/test-prevent-combustion.sh
```

Set `STATIONEERS_IC10_CLI` to the Toolkit executable if `ic10` is not on
`PATH`. This additional test uses `tests/simulation.icsim` and a temporary copy
of the script; it is not run by the package pre-commit hook.
