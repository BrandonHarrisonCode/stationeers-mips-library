# IC10 development

## Configuration style

When practical, place user-configurable values in an ASCII-art box at the very
top of the script. Put the actual definitions inside the box, with inline
comments in the format `# unit | range | description` (use `unitless` when
appropriate), as in the filtration controller. Specify meaningful ranges without
implying they are enforced; use clear comparisons for values with distinct
behaviors.

When devices require housing pin assignments, extend the box with a separate
`PINS` section containing the pin aliases, as in the fuel mixer. Align all
right-hand border pipes vertically, including those in inline comments, and
keep the box aligned when editing its contents. Do not sacrifice functionality
to fit the box or comments within IC10 line or byte limits; omit or simplify
them when necessary.

## Script package layout

Put each new or migrated logical script in its own directory ending in `.script`,
under the appropriate organizational directory. For example:

```text
atmospherics/thermostat.script/
├── README.md
├── thermostat.ic10
└── tests/
    ├── simulation.icsim
    └── thermostat.ictest
```

Keep the package's top-level IC10 programs directly in the `.script` directory.
Keep its Stationeers Toolkit simulation fixtures (`.icsim`) and test suites
(`.ictest`) directly under `tests/`.

The package `README.md` must explain:

- what the script does;
- the in-game hardware connections and setup needed to use it;
- how to operate it in human-readable terms; and
- how to run its tests, what each test suite verifies, and which simulations
  provide their hardware scenarios.

One `.script` package may contain multiple related top-level IC10 programs.
Create a separate package for an unrelated script.

## Incremental adoption

Existing scripts outside `.script` are not checked just because they are in the
repository. When an IC10 program or test fixture is edited, or a new one is
created, move it into a complete `.script` package in the same change. Changes
to any file inside a `.script` package validate and test that package. Deleted
legacy files do not trigger checks.

The pre-commit hook finds changes relative to `HEAD`, including staged,
unstaged, and untracked files. It runs `ic10 check` on each changed package and
`ic10 test` on that package's `tests/` directory. The hook locates the
Stationeers Toolkit CLI on `PATH` or in a VS Code extension directory. If it
cannot find the CLI, set `STATIONEERS_IC10_CLI` to its executable path.

Install prek and the Git hook with:

```sh
uv tool install prek
prek install
```

Run the configured checks manually with `prek run`. To run one package's
Toolkit checks directly:

```sh
ic10 check path/to/name.script
ic10 test path/to/name.script/tests
```

GitHub Actions runs the same checks on pull requests and pushes, comparing the
changed files with the pull request's merge base or the push's previous commit.
For a new branch or a manually dispatched run, it compares against the merge
base with the default branch. If no comparison is available, all tracked files
are treated as new. CI uses the Linux Stationeers Toolkit 0.5.2 release.

To check committed changes locally, set `STATIONEERS_IC10_BASE_REF` to an
ancestor of `HEAD` and run `prek run --from-ref <base> --to-ref HEAD`. With
that variable set, the IC10 hook checks the committed diff instead of local changes.
Run `bash tools/test-changed-ic10-tests.sh` to test the hook's change detection.
