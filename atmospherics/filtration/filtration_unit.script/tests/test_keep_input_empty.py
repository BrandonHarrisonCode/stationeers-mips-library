"""Verify filtration behavior with nondefault MinRatio values."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


PACKAGE = Path(__file__).resolve().parent.parent
CLI = os.environ.get("STATIONEERS_IC10_CLI", "ic10")


def case(name, expected, **fields):
    initial = {
        f'device("filtration-unit").{field}': value
        for field, value in fields.items()
    }
    return {
        "name": name,
        "focusProgram": "filtration-controller",
        "maxTicks": 5,
        "initial": initial,
        "expect": [
            {
                "expression": 'device("filtration-unit").Mode',
                "expected": expected,
                "atTick": 2,
            }
        ],
    }


def main():
    source = (PACKAGE / "filtration_unit.ic10").read_text()
    definition = "define MinRatio 0.0 "
    if source.count(definition) != 1:
        raise ValueError("Expected exactly one default MinRatio definition")

    empty_slots = {
        "slot[0].Occupied": 0,
        "slot[0].PrefabHash": 0,
        "slot[1].Occupied": 0,
        "slot[1].PrefabHash": 0,
    }
    keep_empty_cases = [
        case("empty input stops despite a matching gas", 0, PressureInput=0),
        case(
            "positive input runs without the selected gas",
            1,
            PressureInput=1000,
            RatioMethaneInput=0,
        ),
        case(
            "positive input runs without filters even when hot",
            1,
            PressureInput=0.1,
            TemperatureInput=500,
            **empty_slots,
        ),
        case(
            "zero input stays stopped without filters",
            0,
            PressureInput=0,
            **empty_slots,
        ),
        case(
            "filtered output limit overrides positive input",
            0,
            PressureInput=1000,
            PressureOutput=8000,
            **empty_slots,
        ),
        case(
            "unfiltered output limit overrides positive input",
            0,
            PressureInput=1000,
            PressureOutput2=8000,
            **empty_slots,
        ),
        case(
            "output limit also overrides high input pressure",
            0,
            PressureInput=60001,
            PressureOutput=8000,
            **empty_slots,
        ),
    ]
    normal_cases = [
        case("positive threshold excludes equality", 0, RatioMethaneInput=0.1),
        case("positive threshold accepts greater ratio", 1, RatioMethaneInput=0.101),
        case("positive threshold does not empty unrelated gas", 0, RatioMethaneInput=0),
    ]

    with tempfile.TemporaryDirectory(prefix="filtration-configuration-test-") as directory:
        package = Path(directory)
        tests = package / "tests"
        tests.mkdir()
        shutil.copy(PACKAGE / "tests" / "simulation.icsim", tests)
        test_file = tests / "configuration.ictest"
        for ratio, cases in [
            ("-1", keep_empty_cases),
            ("-0.01", keep_empty_cases),
            ("0.1", normal_cases),
        ]:
            program = source.replace(definition, f"define MinRatio {ratio} ", 1)
            (package / "source.ic10").write_text(program)
            subprocess.run(
                [
                    CLI,
                    "build",
                    str(package / "source.ic10"),
                    "-O",
                    "none",
                    "--output",
                    str(package / "filtration_unit.ic10"),
                ],
                check=True,
            )
            test_file.write_text(
                json.dumps(
                    {"schemaVersion": 1, "scenario": "./simulation.icsim", "cases": cases}
                )
            )
            subprocess.run([CLI, "test", str(test_file)], check=True)


if __name__ == "__main__":
    main()
