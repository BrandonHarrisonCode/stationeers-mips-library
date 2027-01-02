# Three-pump controller: annotated walkthrough

> **Learning copy only.** Do not paste this listing into an IC housing. It adds
> comments, blank lines, and explanations that exceed the in-game program
> limits. The executable program is
> [furnacecontroller3pump.ic10](./furnacecontroller3pump.ic10).

This controller runs repeatedly in an IC housing. It reads a temperature and
pressure target written by the recipe library, estimates how much gas each
external pump should move, and updates the Advanced Furnace and the three
pumps. The simulator tests logic fields directly; they do not reproduce pipe
flow, combustion, or furnace heat transfer.

## Hardware pins

All six devices must be on the controller housing's data network. The pipe
analyzers still need to be physically installed on the corresponding gas pipe
networks.

| Pin | Device |
| --- | --- |
| d0 / d1 | Heat or fuel analyzer / pump |
| d2 / d3 | Coolant analyzer / pump |
| d4 / d5 | Recovered exhaust analyzer / pump |

The batch reads and writes assume a single advanced furnace on this network.

## Registers

| Registers | Use |
| --- | --- |
| r0, r1 | Scratch values. The heat path preserves its fuel divisor in r1 during dose. |
| r2 | Direct fuel detected |
| r3, r4 | Temperature and pressure errors, positive when below target |
| r5, r6 | Target kelvin and kPa. The dose routine reuses r5 after source selection. |
| r7 | Effective heat supply temperature |
| r8, r9 | Source kelvin and kPa. The scaling step reuses r8. |
| r10, r11 | Furnace kelvin and kPa |
| r12, r13, r14 | External heat, coolant and return pump settings |
| r15 | Furnace exhaust setting |

## Annotated program

### Setup and idle gate

Cap is the shared inlet limit in liters. Each iteration starts with all flows at zero. A branch to write actively clears commands from the last cycle. Import slot 0 lets the furnace start before ore melts.

```ic10
define F 545937711
define Cap 10
loop:
yield
move r12 0
move r13 0
move r14 0
move r15 0
lb r0 F On Minimum
beqz r0 write
lb r0 F Reagents Sum
lbs r1 F 0 Occupied Maximum
max r0 r0 r1
beqz r0 write
```

### Targets and outlet

The integer part carries kPa. The fractional part carries kelvin divided by 10,000. Rounding removes encoding noise. Floor each measured value at one to avoid division by zero on startup. Above the 5 kPa tolerance, remove half the excess fraction of a 1,000 L chamber, capped at 100 L.

```ic10
l r0 db Setting
trunc r6 r0
blez r6 write
sub r5 r0 r6
mul r5 r5 10000
round r5 r5
blez r5 write
lb r10 F Temperature Average
lb r11 F Pressure Average
max r10 r10 1
max r11 r11 1
sub r3 r5 r10
sub r4 r6 r11
slt r0 r4 -5
div r15 r4 r11
mul r15 r15 -500
select r15 r0 r15 0
min r15 r15 100
```

### Fuel classification

Use the strongest oxidizer and fuel fractions, counting hydrazine on both sides. Direct fuel uses the existing 3,000 or 6,000 K estimate. Preheated gas uses the measured temperature.

```ic10
l r0 d0 RatioOxygen
l r1 d0 RatioNitrousOxide
l r8 d0 RatioOzone
max r1 r1 r8
sgt r7 r1 r0
max r0 r0 r1
l r1 d0 RatioMethane
l r8 d0 RatioHydrogen
max r1 r1 r8
l r8 d0 RatioHydrazine
max r1 r1 r8
max r0 r0 r8
min r0 r0 r1
sgt r2 r0 0.1
select r7 r7 6000 3000
l r1 d0 Temperature
select r7 r2 r7 r1
```

### Source selection

Within 2 K only a pressure shortfall above 5 kPa calls for input. Otherwise compare twice the signed temperature step times the error with the squared error. This selects exhaust beyond the midpoint toward the goal in either direction. A pressure-only fill compares absolute temperature errors instead.

```ic10
abs r0 r3
sgt r1 r0 2
mul r3 r3 r1
bnez r3 choose
ble r4 5 write
choose:
l r8 d4 Temperature
l r9 d4 Pressure
min r0 r8 r9
blez r0 fresh
sub r1 r8 r10
mul r1 r1 r3
mul r0 r3 r3
mul r1 r1 2
bgt r1 r0 recycle
bnez r3 fresh
sub r1 r8 r5
abs r1 r1
sub r0 r7 r5
abs r0 r0
ble r1 r0 recycle
```

### One source per cycle

Each path calls the same dose routine. Direct fuel gets one third of the calculated pump setting. Only the selected external pump can have a positive command.

```ic10
fresh:
bltz r3 cool
move r8 r7
l r9 d0 Pressure
select r1 r2 3 1
jal dose
div r12 r0 r1
j write
cool:
l r8 d2 Temperature
l r9 d2 Pressure
jal dose
move r13 r0
j write
recycle:
jal dose
move r14 r0
```

### Actuation

Apply every setting even on idle cycles. Request ignition only during direct fuel injection without existing combustion. The internal pump clears the shared inlet during a dose. Outlet control is independent.

```ic10
write:
s d1 Setting r12
s d3 Setting r13
s d5 Setting r14
sgtz r0 r12
s d1 On r0
and r0 r0 r2
lb r1 F Combustion Minimum
sgt r0 r0 r1
sb F Activate r0
sgtz r0 r13
s d3 On r0
sgtz r0 r14
s d5 On r0
max r0 r12 r13
max r0 r0 r14
sgtz r0 r0
mul r0 r0 Cap
sb F SettingInput r0
sb F SettingOutput r15
j loop
```

### Dose estimate

For a pressure-only fill start with the pressure deficit. Otherwise estimate the pressure contribution needed to close the temperature gap using P × (goal − T) / (source − T) × source / T. This is a local approximation assuming equal molar heat capacities. Invalid or wrong-direction sources jump directly to the zero-input write path.

```ic10
dose:
blez r9 write
blez r8 write
move r0 r4
beqz r3 scale
sub r0 r8 r10
mul r5 r0 r3
blez r5 write
div r0 r3 r0
mul r0 r0 r8
div r0 r0 r10
mul r0 r0 r11
```

### Taper and limits

Limit the estimate to the larger of the pressure deficit and 2% of target pressure. Multiply by half the chamber volume and divide by supply pressure to get liters. At target pressure this limits a thermal dose to roughly 1% of target pressure before the pump cap. Combustion and gas in transit can change the actual result.

```ic10
scale:
mul r8 r6 0.02
max r8 r8 r4
min r0 r0 r8
mul r0 r0 500
div r0 r0 r9
min r0 r0 Cap
j ra
```
