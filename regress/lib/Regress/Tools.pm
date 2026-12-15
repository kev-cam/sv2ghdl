package Regress::Tools;
#
# Tool discovery for the regression harness.
#
# Principle (per project direction): prefer the *build-area* version of every
# tool when it is present, falling back to whatever is installed on PATH.
# Each resolver honors an explicit environment override first.
#
use strict;
use warnings;
use Exporter 'import';

our @EXPORT_OK = qw(
    src_root nvc_bin nvc_libdir iverilog_bin vvp_bin verilator_bin
    run_regr_bin unit_test_bin shim_bin tool_versions
    iverilog_steve_bin vvp_steve_bin
    xyce_bin xyce_regr_dir xyce_regr_runner
    gnucap_bin ihp_pdk_dir gnucap2xyce_bin xyce_libdir pyms_dir
    cadence2xyce_bin adms_examples_dir
    ltz_bin ltz_tests_dir ltz_community_dir ltspice_bin
    qspice_dir qspice_sim_bin qspice_qux_bin qspice2xyce_bin qspice_tests_dir
    vamos_vcs_bin python3_bin vamos_tests_dir vacask_build_dir
    hazard3_suite_dir hazard3_mandelbrot_dir hazard3_bench_cxx
    ieee1800_suite_dir ieee1800_dir test1800_bin
);

# Root that holds the sibling source/build trees (nvc, nvc-build, iverilog, ...)
sub src_root { $ENV{SV2GHDL_SRC_ROOT} || '/usr/local/src' }

sub _first_exe { for (@_) { return $_ if defined $_ && length $_ && -x $_ } return undef }

sub _which {
    my $name = shift;
    for my $dir (split /:/, ($ENV{PATH} // '')) {
        my $p = "$dir/$name";
        return $p if -x $p;
    }
    return undef;
}

# nvc: $NVC override -> build tree (nvc-build/bin/nvc) -> PATH
sub nvc_bin {
    my $r = src_root();
    return _first_exe($ENV{NVC}, "$r/nvc-build/bin/nvc", _which('nvc'));
}

# nvc library dir holding std/ and (ideally) sv2vhdl/.
#   build tree:  nvc-build/lib            (has std/, sv2vhdl/ as siblings)
#   installed:   /usr/local/lib/nvc       (has nvc/sv2vhdl under it)
sub nvc_libdir {
    return $ENV{NVC_LIBDIR} if $ENV{NVC_LIBDIR};
    my $bin = nvc_bin() or return undef;
    require Cwd;
    $bin = Cwd::abs_path($bin);
    (my $prefix = $bin) =~ s{/bin/nvc$}{};
    return "$prefix/lib"      if -d "$prefix/lib/sv2vhdl" || -d "$prefix/lib/std";
    return "$prefix/lib/nvc"  if -d "$prefix/lib/nvc";
    return "$prefix/lib";
}

# iverilog: $IVERILOG -> build-area private install -> system PATH -> raw tree.
# The iverilog driver hard-codes its module dir at configure time and can't run
# from the raw build tree, so the "build area" is a private-prefix install
# (iverilog/_install, like iverilog-steve/_install) — preferred over the system
# copy so we test freshly-built code without installing to /usr/local.
sub iverilog_bin {
    my $r = src_root();
    return _first_exe($ENV{IVERILOG},
                      "$r/iverilog/_install/bin/iverilog",
                      _which('iverilog'),
                      "$r/iverilog/driver/iverilog");
}

sub vvp_bin {
    my $r = src_root();
    return _first_exe($ENV{VVP},
                      "$r/iverilog/_install/bin/vvp",
                      _which('vvp'),
                      "$r/iverilog/vvp/vvp");
}

# Upstream "Steve" iverilog, built to a private prefix so it doesn't clobber
# our installed fork. Used for A/B comparison against the same ivtest suite.
sub iverilog_steve_bin {
    my $r = src_root();
    return _first_exe($ENV{IVERILOG_STEVE}, "$r/iverilog-steve/_install/bin/iverilog");
}
sub vvp_steve_bin {
    my $r = src_root();
    return _first_exe($ENV{VVP_STEVE}, "$r/iverilog-steve/_install/bin/vvp");
}

# verilator is a system package here (no local source tree unless fetched).
sub verilator_bin {
    my $r = src_root();
    return _first_exe($ENV{VERILATOR},
                      "$r/verilator/bin/verilator",
                      _which('verilator'));
}

sub run_regr_bin {
    my $r = src_root();
    return _first_exe($ENV{RUN_REGR}, "$r/nvc-build/bin/run_regr");
}

sub unit_test_bin {
    my $r = src_root();
    return _first_exe($ENV{UNIT_TEST}, "$r/nvc-build/bin/unit_test");
}

# sv2ghdl shims live in the repo; prefer the repo copy over an installed one.
sub shim_bin {
    my $name = shift;            # e.g. 'iverilog-sv2ghdl'
    my $r = src_root();
    return _first_exe("$r/sv2ghdl/bin/$name", _which($name));
}

# Best-effort version strings for the run record.
sub tool_versions {
    my %v;
    my $nvc = nvc_bin();
    $v{nvc} = $nvc ? _run_ver("$nvc --version") : undef;
    my $iv  = iverilog_bin();
    $v{iverilog} = $iv ? _run_ver("$iv -V 2>&1") : undef;
    my $vl  = verilator_bin();
    $v{verilator} = $vl ? _run_ver("$vl --version 2>&1") : undef;
    return \%v;
}

sub _run_ver {
    my $cmd = shift;
    my $out = `$cmd 2>&1`;
    return undef unless defined $out;
    ($out) = split /\n/, $out;       # first line
    return undef unless defined $out;    # no output at all
    $out =~ s/^\s+|\s+$//g;
    return $out;
}

# Xyce: $XYCE override -> build tree (xyce-build/src/Xyce) -> PATH
sub xyce_bin {
    my $r = src_root();
    return _first_exe($ENV{XYCE}, "$r/xyce-build/src/Xyce", _which('Xyce'));
}

# Xyce_Regression checkout (TestScripts/run_xyce_regression + Netlists + OutputData)
sub xyce_regr_dir {
    my $r = src_root();
    for my $d ($ENV{XYCE_REGRESSION}, "$r/Xyce_Regression") {
        return $d if defined $d && length $d && -d "$d/TestScripts";
    }
    return undef;
}

sub xyce_regr_runner {
    my $d = xyce_regr_dir() or return undef;
    my $p = "$d/TestScripts/run_xyce_regression";
    return -f $p ? $p : undef;
}

# gnucap (Verilog-A capable build): $GNUCAP override -> PATH
sub gnucap_bin { return _first_exe($ENV{GNUCAP}, _which('gnucap')); }

# Dir holding Xyce's shared library, for LD_LIBRARY_PATH when running the
# build-area Xyce (libxyce.so lives next to the build-area binary).
sub xyce_libdir {
    my $r = src_root();
    for my $d ($ENV{XYCE_LIBDIR}, "$r/xyce-build/src") {
        return $d if defined $d && length $d && -d $d;
    }
    return undef;
}

# gnucap2xyce.pl converter ($GNUCAP2XYCE override -> xyce/utils).
sub gnucap2xyce_bin {
    my $r = src_root();
    for my $p ($ENV{GNUCAP2XYCE}, "$r/xyce/utils/gnucap2xyce.pl") {
        return $p if defined $p && length $p && -f $p;
    }
    return undef;
}

# Build-area PyMS tree (xyce/utils/PyMS). We pin Xyce's PYMS_DIR to this so the
# regression validates the BUILD-AREA PyMS, not whatever is installed under
# share/xyce/PyMS. $PYMS_DIR override wins.
sub pyms_dir {
    my $r = src_root();
    for my $d ($ENV{PYMS_DIR}, "$r/xyce/utils/PyMS") {
        return $d if defined $d && length $d && -d "$d/vae";
    }
    return undef;
}

# cadence2xyce.pl preprocessor (ADMS-example .sp -> Xyce .cir; the deck's .hdl
# directive then auto-compiles the Verilog-A via PyMS at runtime, no -adms).
# $CADENCE2XYCE override -> xyce/utils.
sub cadence2xyce_bin {
    my $r = src_root();
    for my $p ($ENV{CADENCE2XYCE}, "$r/xyce/utils/cadence2xyce.pl") {
        return $p if defined $p && length $p && -f $p;
    }
    return undef;
}

# ADMS-example Verilog-A benchmark decks. Despite the legacy "ADMS" path, these
# .sp decks carry .hdl directives and are run through PyMS (the ADMS replacement).
sub adms_examples_dir {
    my $r = src_root();
    for my $d ($ENV{ADMS_EXAMPLES}, "$r/xyce/utils/ADMS/examples") {
        return $d if defined $d && length $d && -d $d;
    }
    return undef;
}

# IHP-Open-PDK checkout (Verilog-A device models + their gnucap test decks)
sub ihp_pdk_dir {
    my $r = src_root();
    for my $d ($ENV{IHP_PDK}, "$r/IHP-Open-PDK") {
        return $d if defined $d && length $d && -d $d;
    }
    return undef;
}

# ltz: LTspice-compatible Xyce wrapper (the build-area tool under test).
sub ltz_bin {
    my $r = src_root();
    return _first_exe($ENV{LTZ}, "$r/ltz/bin/ltz", _which('ltz'));
}

# ltz's bundled LTspice circuit test corpus.
sub ltz_tests_dir {
    my $r = src_root();
    for my $d ($ENV{LTZ_TESTS}, "$r/ltz/tests/ltspice_circuits") {
        return $d if defined $d && length $d && -d $d;
    }
    return undef;
}

# Larger community LTspice corpus (fetch_tests.sh -> ../ltz-tests): several
# cloned repos of .asc schematics + .cir netlists.
sub ltz_community_dir {
    my $r = src_root();
    for my $d ($ENV{LTZ_TESTS_DIR}, "$r/ltz-tests") {
        return $d if defined $d && length $d && -d $d;
    }
    return undef;
}

# LTspice.exe under Wine — the golden reference for ltz circuit tests. Runs
# headless via xvfb-run (see ltspice_wine_gold memory / Adapter::Ltz). $LTSPICE
# overrides; default is the standard MSI install location in $HOME/ltwine.
sub ltspice_bin {
    my @c = ($ENV{LTSPICE},
             '/mnt/c/Program Files/ADI/LTspice/LTspice.exe',   # native, via WSL interop
             "$ENV{HOME}/ltwine/drive_c/Program Files/ADI/LTspice/LTspice.exe");
    for my $p (@c) { return $p if defined $p && length $p && -f $p; }
    return undef;
}

# QSPICE: Windows-native install, reached from WSL via interop ($QSPICE_DIR
# override -> the standard install path through /mnt/c). -f not -x: the /mnt/c
# mount options decide the execute bit; interop runs .exe regardless.
sub qspice_dir {
    for my $d ($ENV{QSPICE_DIR}, '/mnt/c/Program Files/QSPICE') {
        return $d if defined $d && length $d && -d $d;
    }
    return undef;
}

sub qspice_sim_bin {
    my $d = qspice_dir() or return undef;
    return -f "$d/QSPICE64.exe" ? "$d/QSPICE64.exe" : undef;
}

# QUX.exe is the schematic tool; `QUX -Netlist x.qsch` netlists headlessly.
sub qspice_qux_bin {
    my $d = qspice_dir() or return undef;
    return -f "$d/QUX.exe" ? "$d/QUX.exe" : undef;
}

# qspice2xyce.pl converter ($QSPICE2XYCE override -> xyce/utils).
sub qspice2xyce_bin {
    my $r = src_root();
    for my $p ($ENV{QSPICE2XYCE}, "$r/xyce/utils/qspice2xyce.pl") {
        return $p if defined $p && length $p && -f $p;
    }
    return undef;
}

# QSPICE example-schematic corpus ($QSPICE_TESTS override).
sub qspice_tests_dir {
    for my $d ($ENV{QSPICE_TESTS},
               "$ENV{HOME}/CygHome/qspice-tests/circuits",
               "$ENV{HOME}/qspice-tests/circuits",
               src_root() . '/qspice-tests/circuits') {
        return $d if defined $d && length $d && -d $d;
    }
    return undef;
}

# vamos's vcs personality: the checkout's drop-in shim (shims/vcs -> bin/vamos).
# $VAMOS_VCS override -> <src root>/sv2ghdl/shims/vcs.
sub vamos_vcs_bin {
    my $r = src_root();
    return _first_exe($ENV{VAMOS_VCS}, "$r/sv2ghdl/shims/vcs");
}

sub python3_bin { _first_exe($ENV{PYTHON3}, _which('python3')) }

# vamos's unit tests: tests/vamos of the sv2ghdl checkout this harness runs
# from ($VAMOS_TESTS_DIR overrides).
sub vamos_tests_dir {
    return $ENV{VAMOS_TESTS_DIR} if $ENV{VAMOS_TESTS_DIR};
    require File::Basename;
    require Cwd;
    my $lib = File::Basename::dirname(Cwd::abs_path(__FILE__));   # regress/lib/Regress
    my $d = Cwd::abs_path("$lib/../../../tests/vamos");
    return (defined $d && -d $d) ? $d : undef;
}

# The VACASK build vamos and the cosim demos use: $VAMOS_VACASK_HOME (what
# vamos itself reads; a VACASK candidate sets it to its build), else
# <src root>/VACASK/build.
sub vacask_build_dir {
    my $d = $ENV{VAMOS_VACASK_HOME} || src_root() . '/VACASK/build';
    return -d "$d/simulator" ? $d : undef;
}

# The hazard3 suite's fixtures (testbench, firmware images, goldens, scripts):
# tests/hazard3_mandelbrot of the sv2ghdl checkout this harness runs from.
sub hazard3_suite_dir {
    return $ENV{HAZARD3_SUITE_DIR} if $ENV{HAZARD3_SUITE_DIR};
    require File::Basename;
    require Cwd;
    my $lib = File::Basename::dirname(Cwd::abs_path(__FILE__));   # regress/lib/Regress
    my $d = Cwd::abs_path("$lib/../../../tests/hazard3_mandelbrot");
    return (defined $d && -d $d) ? $d : undef;
}

# Checkout of verilator-hazard3-mandelbrot-testbench (the Verijit test case the
# hazard3 suite is built from), with its Hazard3 submodule.
# $HAZARD3_MANDELBROT_DIR (when set, the only place looked at) ->
# <src root>/verilator-hazard3-mandelbrot-testbench -> the same under $HOME
# (the src root may not be writable). tests/hazard3_mandelbrot/setup.sh
# clones it into the first of those it can write to.
sub hazard3_mandelbrot_dir {
    my $name = 'verilator-hazard3-mandelbrot-testbench';
    my @c = (defined $ENV{HAZARD3_MANDELBROT_DIR} && length $ENV{HAZARD3_MANDELBROT_DIR})
          ? ($ENV{HAZARD3_MANDELBROT_DIR})
          : (src_root() . "/$name", ($ENV{HOME} ? "$ENV{HOME}/$name" : ()));
    for my $d (@c) { return $d if -f "$d/soc.tmpl.v" && -d "$d/Hazard3/hdl" }
    return undef;
}

# tests/ieee1800: the pin (UPSTREAM) and setup.sh of the ieee1800 suite.
sub ieee1800_suite_dir {
    return $ENV{IEEE1800_SUITE_DIR} if $ENV{IEEE1800_SUITE_DIR};
    require File::Basename;
    require Cwd;
    my $lib = File::Basename::dirname(Cwd::abs_path(__FILE__));   # regress/lib/Regress
    my $d = Cwd::abs_path("$lib/../../../tests/ieee1800");
    return (defined $d && -d $d) ? $d : undef;
}

# Checkout of IEEE1800-2023-tests (the ieee1800 suite's tests and its runner,
# test1800). $IEEE1800_TESTS_DIR (when set, the only place looked at) ->
# <src root>/IEEE1800-2023-tests -> the same under $HOME (the src root may
# not be writable). tests/ieee1800/setup.sh clones it into the first of those
# it can write to.
sub ieee1800_dir {
    my $name = 'IEEE1800-2023-tests';
    my @c = (defined $ENV{IEEE1800_TESTS_DIR} && length $ENV{IEEE1800_TESTS_DIR})
          ? ($ENV{IEEE1800_TESTS_DIR})
          : (src_root() . "/$name", ($ENV{HOME} ? "$ENV{HOME}/$name" : ()));
    for my $d (@c) { return $d if -d "$d/tests" && -f "$d/Cargo.toml" }
    return undef;
}

# The checkout's built runner, or undef.
sub test1800_bin {
    my $d = ieee1800_dir() or return undef;
    return _first_exe("$d/target/release/test1800");
}

# C++ compiler for the hazard3 benchmark build (upstream's Makefile verilates
# with --compiler clang). $HAZARD3_BENCH_CXX -> clang++-19 -> clang++ -> g++.
# Returns (path, verilator --compiler value).
sub hazard3_bench_cxx {
    if (my $o = $ENV{HAZARD3_BENCH_CXX}) {
        my $p = ($o =~ m{/}) ? $o : _which($o);
        return ($p, ($o =~ /clang/ ? 'clang' : 'gcc')) if $p && -x $p;
        return (undef, undef);
    }
    for my $n (qw(clang++-19 clang++)) {
        my $p = _which($n);
        return ($p, 'clang') if $p;
    }
    my $g = _which('g++');
    return $g ? ($g, 'gcc') : (undef, undef);
}

1;
