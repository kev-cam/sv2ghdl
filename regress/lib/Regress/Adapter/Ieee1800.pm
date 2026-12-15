package Regress::Adapter::Ieee1800;
#
# ieee1800 suite: the IEEE 1800-2023 (SystemVerilog) conformance tests of
# https://github.com/andy-thomason/IEEE1800-2023-tests, run by the repo's own
# runner, test1800 (Rust). 1478 self-checking tests, one directory per clause
# of the standard; a test passes when the tool accepts legal code, rejects
# what the standard calls an error (:should_fail_because:), and the
# simulation prints PASS (or the :expect: lines).
#
# Blocks (params{tool}):
#   verilator     the build-area verilator      (test1800 -p verilator)
#   iverilog      the build-area iverilog + vvp (test1800 -p icarus)
#   iverilog-nvc  nvc through iverilog-sv2ghdl / vvp-sv2ghdl, presented as
#                 `iverilog` and `vvp` by bin/as-iverilog (test1800 finds vvp
#                 beside iverilog)           (test1800 -p icarus)
#
# Test names are test1800's: <clause dir>/<section dir>/<file without .sv>.
# A failure's log is test1800's reproducer (failures/<name, / as __>.md:
# the requirement, the source, the commands and the tool's output). --filter
# takes comma-separated substrings of test names or section numbers (one -k
# each); one that selects no test is an error (filter_check).
#
# Upstream checkout: Regress::Tools::ieee1800_dir, pinned in
# tests/ieee1800/UPSTREAM. When there is none, or its runner is not built,
# the adapter runs tests/ieee1800/setup.sh (git clone + cargo build).
# Work dir: <run workdir>/ieee1800-<block>.
#
use strict;
use warnings;
use File::Path qw(remove_tree make_path);
use File::Temp qw(tempfile);
use Regress::Tools qw(src_root ieee1800_suite_dir ieee1800_dir test1800_bin
                      verilator_bin iverilog_bin shim_bin);
use Regress::Util  qw(run_capture);

# Ready when the checkout and its runner are here, or can be made (git, cargo).
sub ready {
    my $s = ieee1800_suite_dir() or return 0;
    return 0 unless -f "$s/UPSTREAM" && -x "$s/setup.sh";
    return 1 if test1800_bin();
    return (Regress::Tools::_which('git') && Regress::Tools::_which('cargo')) ? 1 : 0;
}

sub _pinned {
    my $s = ieee1800_suite_dir() or return undef;
    open my $fh, '<', "$s/UPSTREAM" or return undef;
    while (<$fh>) { return $1 if /^UPSTREAM_COMMIT=([0-9a-f]+)/ }
    return undef;
}

# The tool and test1800 profile of a block: (exe, profile) or (undef, why).
sub _tool {
    my $block = shift;
    my $t = $block->{params}{tool} // '';
    if ($t eq 'verilator') {
        my $v = ($block->{env} || {})->{VERILATOR} || verilator_bin();
        return $v ? ($v, 'verilator') : (undef, 'no verilator');
    }
    if ($t eq 'iverilog') {
        my $iv = ($block->{env} || {})->{IVERILOG} || iverilog_bin();
        return $iv ? ($iv, 'icarus') : (undef, 'no iverilog');
    }
    if ($t eq 'iverilog-nvc') {
        my $shim = shim_bin('iverilog-sv2ghdl') or return (undef, 'no iverilog-sv2ghdl');
        (my $as = $shim) =~ s{/iverilog-sv2ghdl$}{/as-iverilog/iverilog};
        return -x $as ? ($as, 'icarus') : (undef, "no $as");
    }
    return (undef, "unknown tool '$t'");
}

sub _k_args {
    my $filter = shift;
    return () unless defined $filter && length $filter;
    return map { ('-k', $_) } grep { length } split /,/, $filter;
}

# undef when --filter selects a test (or cannot be checked yet), else why not.
sub filter_check {
    my ($block, $filter) = @_;
    return undef unless defined $filter && length $filter;
    my $bin = test1800_bin() or return undef;
    my $dir = ieee1800_dir() or return undef;
    my ($fh, $tmp) = tempfile('ieee1800-list-XXXXXX', TMPDIR => 1, UNLINK => 1);
    close $fh;
    # run_capture returns the output only through its log file
    my ($rc, $out) = run_capture([$bin, '--list', '-t', "$dir/tests", _k_args($filter)],
                                 dir => $dir, log => $tmp);
    unlink $tmp;
    return undef if $rc == 0 && $out =~ /\S/;
    return "--filter '$filter' selects no test of $block->{name}";
}

sub run {
    my ($class, $block, %opt) = @_;
    my $suite = ieee1800_suite_dir() or return _err($block, 'tests/ieee1800 not found');

    # the checkout, at the pinned commit, with its runner built
    if (!test1800_bin()) {
        my ($fh, $tmp) = tempfile('ieee1800-setup-XXXXXX', TMPDIR => 1, UNLINK => 1);
        close $fh;
        my ($rc, $out) = run_capture(["$suite/setup.sh"], log => $opt{log} || $tmp);
        return _err($block, "tests/ieee1800/setup.sh failed: " . _last_line($out))
            if $rc != 0 || !test1800_bin();
    }
    my $dir = ieee1800_dir();
    my $bin = test1800_bin();
    my $pin = _pinned();
    my $head = '';
    if (open my $gh, '-|', 'git', '-C', $dir, 'rev-parse', 'HEAD') {
        $head = <$gh> // ''; close $gh; chomp $head;
    }
    return _err($block, "$dir is at $head, not the pinned $pin (tests/ieee1800/UPSTREAM)")
        if $pin && $head ne $pin;

    my ($exe, $profile) = _tool($block);
    return _err($block, $profile) unless $exe;
    if (my $why = filter_check($block, $opt{filter})) {
        return _err($block, $why);
    }

    (my $safe = $block->{name}) =~ s{[/ ]}{_}g;
    my $out = ($opt{workdir} || "$dir/results") . "/ieee1800-$safe";
    remove_tree($out) if -d $out;
    make_path($out);

    my @cmd = ($bin, $exe, '-p', $profile, '-t', "$dir/tests", '-o', $out,
               '-j', ($opt{jobs} || 8), '--timeout', ($block->{params}{timeout} || 120),
               _k_args($opt{filter}));
    my ($exit, $text) = run_capture(\@cmd,
        dir => $dir, env => $block->{env}, path_prepend => $block->{path_prepend},
        log => $opt{log} || "$out/test1800.log");

    # "[PASS] <name>" / "[FAIL] <name>: <reason>" / "[INVALID] <path>: <why>"
    my @r;
    for my $line (split /\n/, $text) {
        if ($line =~ /^\[PASS\] (\S+)\s*$/) {
            push @r, { test_name => $1, status => 'pass', message => 'PASS' };
        } elsif ($line =~ /^\[FAIL\] (\S+?): (.*)$/) {
            my ($name, $why) = ($1, $2);
            (my $f = $name) =~ s{/}{__}g;
            push @r, { test_name => $name, status => 'fail', message => $why,
                       log_path => "$out/failures/$f.md" };
        } elsif ($line =~ /^\[INVALID\] (\S+?): (.*)$/) {
            (my $name = $1) =~ s{^.*?/tests/}{};
            $name =~ s{\.sv$}{};
            push @r, { test_name => $name, status => 'error', message => "invalid test: $2" };
        }
    }
    return _err($block, 'test1800: ' . _last_line($text)) if !@r;
    return { exit_code => $exit, results => \@r };
}

sub _last_line {
    my $t = shift // '';
    my @l = grep { /\S/ } split /\n/, $t;
    return @l ? $l[-1] : '(no output)';
}

sub _err {
    my ($block, $msg) = @_;
    return { exit_code => 2, results => [
        { test_name => $block->{name}, status => 'error', message => $msg } ] };
}

1;
