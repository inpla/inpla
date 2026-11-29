# tools: visualising Inpla execution profiles

This folder contains gnuplot scripts that visualise the execution profiles produced by
Inpla in parallel execution simulation mode (the `-s` option).

| Script | What it draws | Documentation |
|---|---|---|
| `parallel_analysis.plt` | executed active pairs per step as bars stacked by rewrite rule (left axis), and the number of agents as a line (right axis) | [parallel_analysis.md](parallel_analysis.md) |
| `parallel_width.plt` | executions per round as horizontal bars (rounds run top to bottom), with an optional agents line on a second axis | [parallel_width.md](parallel_width.md) |

Both scripts read the same CSV and choose the output format (`.pdf`, `.eps`, `.png`)
from the extension of `outfile`.

## Requirements

- Inpla (with the `-s` option)
- gnuplot (with the cairo terminals: `pngcairo`, `epscairo`, `pdfcairo`)

## Quick start

Run Inpla in parallel execution simulation mode. The CSV is written to STDERR:

```
./inpla -f add1.in -s 0 2> tmp.csv
```

`-s 0` simulates unbounded parallelism. A positive number, for example `-s 8`, limits
the number of executions per round to that number.

Draw the profile:

```
gnuplot -e "file='tmp.csv'; outfile='add1.pdf'" tools/parallel_analysis.plt
gnuplot -e "file='tmp.csv'; outfile='add1_width.pdf'" tools/parallel_width.plt
```

All commands assume execution from the project root directory:

```
project/
├── inpla
├── add1.in
├── tmp.csv
└── tools/
    ├── parallel_analysis.plt
    ├── parallel_analysis.md
    ├── parallel_width.plt
    ├── parallel_width.md
    └── README.md
```

## CSV format

```
step,exec(<num>),remained,agents,rule1,rule2,...
```

| Column | Content |
|---|---|
| 1 | `step`: the round number |
| 2 | `exec(<num>)`: the number of active pairs executed in this step (`<num>` is the value given to `-s`) |
| 3 | the number of active pairs still left in the stack |
| 4 | `agents`: the number of agents in the net |
| 5 and later | the number of executions of each rule in this step |

The first row is a header and is skipped by the scripts. Both scripts read the numeric
columns by position.

From this CSV, the following quantities can be read directly:

- **total work**: the sum of the `exec` column,
- **parallel depth**: the last `step`,
- **peak number of agents**: the maximum of the `agents` column.

`parallel_width.plt` prints these values to the console after drawing.

## Which script to use

- Use **`parallel_analysis.plt`** to see which rules are executed over time and how the
  number of agents changes.
- Use **`parallel_width.plt`** to see the shape of the parallel profile (how many
  executions per round, and for how many rounds), for example to compare two
  formulations of the same computation side by side. It can also hide the title and fix
  the axis limits, which is convenient for figures described by a caption.

To compare several runs, fix the axis limits to the same values in every figure
(`x_max`, `y_max`, `y2_max` for `parallel_analysis.plt`; `x_max`, `y_max`, `agents_max`
for `parallel_width.plt`).

## Notes

- The scripts take their parameters from `gnuplot -e "name=value; ..."`. Strings are
  quoted with single quotes, as in `file='tmp.csv'`.
- Use `title_text`, not `title`, to set a title, to avoid a clash with gnuplot's
  `set title`.
- See each `.md` file for the full list of parameters and their defaults.
