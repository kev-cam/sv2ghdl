# ieee1800: IEEE 1800-2023 conformance tests

The regress suite `ieee1800` runs the SystemVerilog conformance tests of
[IEEE1800-2023-tests](https://github.com/andy-thomason/IEEE1800-2023-tests)
with that repository's own runner, `test1800`: 1478 self-checking tests,
one directory per clause of the standard. A test passes when the tool
accepts legal code, reports an error where the standard requires one, and
the simulation prints `PASS` (or the test's expected lines).

Nothing from upstream is copied here (it has no licence file): `UPSTREAM`
pins the commit, and `setup.sh` clones it and builds `test1800` (cargo).
regress runs `setup.sh` itself the first time; the checkout goes to
`$IEEE1800_TESTS_DIR`, else `/usr/local/src/IEEE1800-2023-tests` when that
is writable, else `~/IEEE1800-2023-tests`.

| Block | Tool |
|---|---|
| `ieee1800/verilator` | the build-area Verilator (`test1800 -p verilator`) |
| `ieee1800/iverilog` | the build-area iverilog and vvp (`test1800 -p icarus`) |
| `ieee1800/iverilog-nvc` | nvc through `iverilog-sv2ghdl` and `vvp-sv2ghdl`, which `bin/as-iverilog` presents as `iverilog` and `vvp` |

    ./regress run ieee1800/verilator ieee1800/iverilog ieee1800/iverilog-nvc
    ./regress run ieee1800/iverilog-nvc --filter 27.04,27.05    # test names or section numbers
    ./run_my_regressions.py ieee1800

A failure's log is test1800's reproducer: the requirement, the source, the
commands to rerun it and the tool's output. The iverilog block and the nvc
block are in the iverilog and nvc gates (`Regress::Gate`).

No block for nvc through the Verilator shim: `verilator-sv2ghdl` hands
anything its `--binary` path does not take (test1800 passes `-Mdir`) to
the real Verilator, so such a block would mostly measure Verilator.

## First run (2026-12-15, regress run #489, upstream bb51787)

| Block | Passed | Failed | Wall time |
|---|---:|---:|---:|
| `ieee1800/verilator` (5.051 devel) | 961 | 517 | ~3 min |
| `ieee1800/iverilog` (13.0 devel 82b5871) | 1001 | 477 | 30 s |
| `ieee1800/iverilog-nvc` | 725 | 753 | 21 s |

20 jobs on clevo-lx; the three blocks run in parallel in 81 s.
`18-constrained-random/18.06-randomization-methods/failed_randomize_keeps_values`
under Verilator is flaky: its model was once killed by a signal in a full
run, and passed 6 of 6 times alone.
