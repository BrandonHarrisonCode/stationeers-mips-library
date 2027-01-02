# Advanced furnace controller

This package contains two cooperating IC10 programs:

- `furnacelibrary.ic10` selects one of 17 ingot recipes, opens the furnace
  mould only when the selected recipe matches the furnace's `RecipeHash`, and
  sends a temperature/pressure target to the three-pump controller.
- `furnacecontroller3pump.ic10` reads that target, controls heat/fuel, coolant,
  and waste pumps, and operates the advanced furnace's built-in pumps and
  ignition.

The library is for the Advanced Furnace and supports its 17 ingot recipes.
It does not select charcoal or solid fuel.

For a heavily commented, non-runnable walkthrough of the controller, see
[furnacecontroller3pump.explained.md](./furnacecontroller3pump.explained.md).

## Hardware and setup

Use two powered IC housings on the same data network: one for each program.
Keep the Advanced Furnace and all six pipe devices on that data network too.

### Recipe library housing

Set these housing pins before loading `furnacelibrary.ic10`:

| Pin | Device | Required |
| --- | --- | --- |
| `d0` | Advanced Furnace | Yes |
| `d1` | Logic Button, next recipe | No |
| `d2` | Logic Button, previous recipe | No |
| `d3` | Logic Dial, recipe number | No |
| `d4` | IC housing running `furnacecontroller3pump.ic10` | Yes |

Use the dial to select recipe numbers 1–17. Alternatively, connect both
next/previous buttons; connect either the dial or the complete button pair for
recipe selection. The program writes its current recipe hash to its own
housing `Setting`.

### Three-pump controller housing

Set all six pins before loading `furnacecontroller3pump.ic10`:

| Pin | Device |
| --- | --- |
| `d0` | Pipe Analyzer for the heat/fuel supply |
| `d1` | Volume Pump controlling the heat/fuel supply |
| `d2` | Pipe Analyzer for the coolant supply |
| `d3` | Volume Pump controlling the coolant supply |
| `d4` | Pipe Analyzer for the furnace waste line |
| `d5` | Volume Pump controlling the waste line |

The controller addresses the Advanced Furnace by its current prefab hash,
`545937711`; keep exactly one Advanced Furnace on this data network. The recipe library writes an
encoded temperature/pressure target to this housing's `Setting`.

For heat recovery, connect the waste pump inlet to a reservoir of spent
gas and its outlet to the shared furnace inlet. Measure reservoir conditions
upstream of the pump. Keep a separate overflow path for excess exhaust.
Use only gas suitable for returning to the furnace. The controller checks
waste temperature and pressure and assumes the exhaust is noncombustible.

## Elmotrix video and setup notes

Elmotrix's [Furnace Expo 2022](https://www.youtube.com/watch?v=5qIjdg7p2cI)
(4:36) is a showcase, not a step-by-step installation guide. Its description
links to the [Advanced Furnace Controll Workshop
collection](https://steamcommunity.com/sharedfiles/filedetails/?id=2432836366),
which documents the three readout-and-pump paths listed above. Neither source
provides a complete pipe-routing diagram or specifies an exact fuel/oxidizer
recipe, coolant gas, or operating pressure.

The 2022 collection says its controllers can use fuel directly in place of
heated gas. Later [comments on the three-pump
workshop item](https://steamcommunity.com/sharedfiles/filedetails/?id=2849136305)
report that, after game changes, feeding raw fuel and oxidizer can burn slowly
or behave unreliably; some players instead pre-burn the mixture and feed hot
gas from a reservoir. These are community reports, not official requirements
or behavior verified by this package. The supported gases detected by this
controller are listed below; test the behavior in your game version.

One later workshop comment also warns that routing three pumps through the same
small pipe segment can overpressure it. Treat this as a sizing caution, not a
universal pipe-layout specification: use pipework rated for the pressures and
flows in your build.

## Operation and recipe windows

Choose a recipe on the dial, or use the next/previous buttons. The library
clamps the furnace's current temperature and pressure to a conservative
subrange for that recipe and passes the result to the three-pump controller.
It opens the mould only when the furnace reports the selected ingot's
`RecipeHash`. The controller adjusts its three external volume pumps, the
Advanced Furnace's built-in input/output settings, and ignition from the
measured pipe and furnace values.

### Running a batch

1. Select the recipe and wait for the library to update the target before
   loading material. The controller skips empty preheating.
2. Load the input slot. Either an occupied import slot or remaining reagents
   keeps the controller active. Once both clear, or the furnace turns off,
   it zeros both internal settings, all three pump settings and ignition,
   and turns the external pumps off. A zero target also inhibits operation.
3. During a batch the controller selects one source per cycle. For example,
   heating from 800 K toward 1,000 K favors exhaust above 900 K. Cooling from
   1,200 K toward 1,000 K favors exhaust below 1,100 K. When only pressure
   needs raising, it favors exhaust at least as close to target temperature
   as the heat source. Otherwise it uses the heat line for pressure.
4. The controller reduces the dose near target and stops correcting within
   2 K and 5 kPa. The external pump ceiling is 10 L per cycle, divided by
   three for direct fuel. The internal intake runs at 10 L during a dose.
   The output responds independently to excess pressure, up to 100 L.

Idle stops active pressure correction too. Keep independent pressure relief
for residual heat, combustion and exhaust storage. The controller cannot
stop a reaction already underway. It does not manage a heat exchanger.

### Recipe windows

All 17 ingot recipe windows were checked against
[Furnaces and alloys](https://stationeers.de/en/knowledge/alloys), game data
version `0.2.6428.27798`, and the later official
[Low Orbit Update notes](https://store.steampowered.com/news/app/544550/view/394791526213877873),
which added upper limits to several superalloy recipes. The library's
configured subranges remain inside the updated windows:

| Recipe | Current game window (temperature; pressure) | Library target |
| --- | --- | --- |
| Lead | from 400 K; from 100 kPa | 500–2,000 K; 200–10,000 kPa |
| Iron | from 800 K; from 100 kPa | 900–2,000 K; 200–10,000 kPa |
| Gold | from 600 K; from 100 kPa | 700–2,000 K; 200–10,000 kPa |
| Copper | from 600 K; from 100 kPa | 700–2,000 K; 200–10,000 kPa |
| Nickel | from 800 K; from 100 kPa | 900–2,000 K; 200–10,000 kPa |
| Silver | from 600 K; from 100 kPa | 700–2,000 K; 200–10,000 kPa |
| Silicon | from 900 K; from 100 kPa | 1,000–2,000 K; 200–10,000 kPa |
| Electrum | from 600 K; 800–2,400 kPa | 700–900 K; 1,000–2,000 kPa |
| Invar | 1,200–1,500 K; 18,000–20,000 kPa | 1,300–1,400 K; 19,000 kPa |
| Constantan | from 1,000 K; from 20,000 kPa | 1,100–2,000 K; 21,000–30,000 kPa |
| Solder | 350–550 K; from 1,000 kPa | 400–500 K; 1,000–10,000 kPa |
| Steel | from 900 K; from 1,000 kPa | 1,000–2,000 K; 1,100–10,000 kPa |
| Astroloy | 1,000–2,000 K; 30,000–40,000 kPa | 1,100–2,000 K; 31,000–39,000 kPa |
| Hastelloy | 950–1,000 K; 25,000–30,000 kPa | 975 K; 26,000–29,000 kPa |
| Inconel | 600–900 K; 23,500–24,000 kPa | 700–900 K; 23,750 kPa |
| Stellite | 1,800–2,500 K; 10,000–20,000 kPa | 1,900–2,100 K; 11,000–19,000 kPa |
| Waspaloy | 400–800 K; 50,000–60,000 kPa | 500–700 K; 51,000 kPa |

The [Gases Update](https://store.steampowered.com/news/app/544550/view/491593545667313734)
renamed Volatiles to Methane, so the controller reads `RatioMethane`, not the
obsolete `RatioVolatiles`. The heat/fuel analyzer also recognizes methane or
hydrogen with oxygen, nitrous oxide, or ozone, and gaseous hydrazine as a
monopropellant. Alcohol and liquid-gas ratios are intentionally ignored. The
highest recognized fuel and oxidizer ratios must each exceed 0.1; gaseous
hydrazine is counted in both groups and can qualify by itself.

For in-game use, build both programs without optimization and paste the
generated output into their respective IC housings:

```sh
ic10 build furnace/advanced_furnace_controller.script/furnacelibrary.ic10 -O none --stdout --no-sidecars
ic10 build furnace/advanced_furnace_controller.script/furnacecontroller3pump.ic10 -O none --stdout --no-sidecars
```

Do not use an optimizing build: the library's recipe dispatch uses a dynamic
relative jump and the controller returns through `ra`. The Toolkit correctly
rejects builds that remove lines around those branches. The unoptimized
outputs fit the 128-line and 4,096-byte limits. Source comments are omitted
where needed to keep the programs within those limits. The controller also
inlines some register aliases and constants to fit the gas detection; pin
assignments and configuration are documented here.

## Tests

Run from the repository root with the Stationeers Toolkit CLI:

```sh
ic10 check furnace/advanced_furnace_controller.script
ic10 test furnace/advanced_furnace_controller.script/tests
```

`tests/furnace_library.ictest` uses `tests/simulation-library.icsim`. It checks
recipe selection and target encoding, including the Solder minimum pressure
and the current upper temperature limits for Astroloy, Inconel, and Stellite,
plus the Waspaloy pressure window.

`tests/three_pump_controller.ictest` uses
`tests/simulation-three-pump.icsim`. It checks recognition of methane in the
heat/fuel supply, hydrogen with the supported oxidizers, standalone hydrazine,
and rejection of methane without an oxidizer, oxidizer-only, and
alcohol/liquid-ratio inputs. It also checks that the external pumps follow the
furnace power state.

The controller tests also exercise raw ore admission, ejection, power loss,
zero targets, dose tapering, exhaust selection for heating, cooling and filling,
empty supplies, wrong-direction heat and pressure bleed.

The simulations set analyzer and furnace logic fields directly. They do not
model gas flow, combustion, heat transfer, furnace chemistry, or physical
recipe production; verify those behaviors in-game.
