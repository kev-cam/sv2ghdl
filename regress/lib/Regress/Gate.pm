package Regress::Gate;
#
# CI gate: validate a candidate ref of a simulator repo and fast-forward
# origin/main if it introduces no regressions.
#
# Pipeline (each step recorded in the gate_job row so the dashboard can show
# progress): fetch origin -> resolve+checkout the candidate ref in the
# build-area repo -> build (build-area, per-repo recipe) -> run that repo's
# regressions through ./regress -> detect pass->fail regressions vs the
# previous run -> if clean and push requested, `git push origin <sha>:main`
# (no force, so a non-fast-forward is refused).
#
use strict;
use warnings;
use Regress::Tools qw(src_root);
use Regress::Util  qw(run_capture);
use Regress::DB;

# which blocks to run when gating each repo (everything that exercises it)
our %REPO_BLOCKS = (
    iverilog => [qw(ivtest/iverilog sv-tests/iverilog ivtest/nvc-vhdl ivtest/iverilog-nvc
                    ieee1800/iverilog ieee1800/iverilog-nvc)],
    nvc      => [qw(nvc/regr nvc/unit ivtest/nvc-vhdl ivtest/iverilog-nvc
                    ieee1800/iverilog-nvc)],
    xyce     => [qw(xyce/regr xyce/ihp-pdk xyce/pyms)],
    VACASK   => [qw(vamos/unit vamos/cosim-vacask)],
);

# the directory beside a repo that holds its build (none: built in the tree)
our %BUILD_AREA = (nvc => 'nvc-build', xyce => 'xyce-build');

sub repo_dir { src_root() . '/' . $_[0] }

# run the gate. opts: db, gate_id, repo, ref, target, push, jobs, regress_bin,
# logdir, no_build, no_fetch, filter, push_remote, push_branch.
sub run {
    my (%o) = @_;
    my $db   = Regress::DB->new(path => $o{db});     # writable, own connection
    my $gid  = $o{gate_id};
    my $repo = $o{repo} or return _fail($db, $gid, "no repo");
    my $dir  = repo_dir($repo);
    return _fail($db, $gid, "no repo dir $dir") unless -d "$dir/.git";
    my $ref  = $o{ref} // 'HEAD';
    my $jobs = $o{jobs} || 16;
    my $logdir = $o{logdir} || "/tmp";
    my $blocks = $REPO_BLOCKS{ $o{target} // $repo } || $REPO_BLOCKS{$repo}
        or return _fail($db, $gid, "no blocks for target/repo $repo");

    # 1. fetch + resolve candidate sha
    $db->update_gate($gid, state => 'fetching');
    unless ($o{no_fetch}) {
        my ($rc) = run_capture(['git', '-C', $dir, 'fetch', 'origin', '--quiet'],
                               log => "$logdir/gate-fetch.log");
        return _fail($db, $gid, "git fetch failed") if $rc != 0;
    }
    my ($rc, $sha) = run_capture(['git', '-C', $dir, 'rev-parse', $ref],
                                 log => "$logdir/gate-rev.log");
    chomp $sha;
    return _fail($db, $gid, "cannot resolve ref '$ref'") if $rc != 0 || $sha !~ /^[0-9a-f]{7,}/;
    $db->update_gate($gid, sha => $sha);

    # 2. checkout candidate (detached) in the build-area repo
    ($rc) = run_capture(['git', '-C', $dir, 'checkout', '--detach', '--force', $sha],
                        log => "$logdir/gate-checkout.log");
    return _fail($db, $gid, "checkout $sha failed") if $rc != 0;

    # 3. build the build-area
    unless ($o{no_build}) {
        $db->update_gate($gid, state => 'building');
        my ($ok, $msg) = build_repo($repo, $jobs, $logdir);
        return _fail($db, $gid, "build failed: $msg") unless $ok;
    }

    # 4. run the repo's regressions through ./regress
    $db->update_gate($gid, state => 'testing');
    my $notes = "gate #$gid $repo\@" . substr($sha, 0, 12);
    my @cmd = ($o{regress_bin}, 'run', @$blocks, '--seq', '--db', $o{db}, '--notes', $notes);
    push @cmd, ('--filter', $o{filter}) if defined $o{filter} && length $o{filter};
    my ($trc, $tout) = run_capture(\@cmd, log => "$logdir/gate-regress.log");
    my ($run_id) = $tout =~ /Run #(\d+)/;
    if (!defined $run_id && $trc != 0) {
        # regress run stopped before recording a run (e.g. a --filter that selects no
        # test of any block): judging the latest earlier run instead would be wrong
        my ($why) = $tout =~ /^(regress run: .*)$/m;
        return _fail($db, $gid, $why // "regress run failed (rc $trc) before recording a run");
    }
    $run_id //= $db->latest_run_id;
    $db->update_gate($gid, run_id => $run_id);

    # 5. detect regressions vs the repo's main baseline (not whatever ran last)
    my $base = $db->get_baseline($repo);
    my $base_run = $base ? $base->{run_id} : undef;
    $db->update_gate($gid, baseline_run_id => $base_run) if $base_run;
    my $regr = $base_run ? $db->regressions_vs_baseline($run_id, $base_run) : [];
    my $clean = (@$regr == 0) ? 1 : 0;
    $db->update_gate($gid, clean => $clean);
    my $base_note = $base_run ? "vs baseline run #$base_run" : "no main baseline set for $repo";

    # 6. fast-forward origin/main if clean and requested
    my $pushed = 0;
    my $summary;
    if (!$clean) {
        $summary = scalar(@$regr) . " regression(s) $base_note: "
                 . join(', ', map { "$_->{block}:$_->{test} ($_->{was}->$_->{now})" }
                                  @$regr[0 .. ($#$regr < 5 ? $#$regr : 5)]);
    } elsif ($o{push}) {
        $db->update_gate($gid, state => 'pushing');
        my $remote = $o{push_remote} || 'origin';
        # Default branch is the repo's own (nvc uses master, not main): resolve
        # from origin/HEAD, else fall back to whichever of master|main exists.
        my $branch = $o{push_branch} || default_branch($dir, $remote);
        my ($prc, $pout) = run_capture(
            ['git', '-C', $dir, 'push', $remote, "$sha:refs/heads/$branch"],
            log => "$logdir/gate-push.log");
        if ($prc == 0) {
            $pushed = 1;
            $summary = "clean ($base_note); fast-forwarded $remote/$branch to " . substr($sha, 0, 12);
            run_capture(['git', '-C', $dir, 'checkout', '--force', $branch], log => "$logdir/gate-co-main.log");
            # main now == this candidate -> it becomes the new baseline for $repo
            $db->set_baseline($repo, $run_id, $sha, "gate #$gid FF $remote/$branch");
        } else {
            $summary = "clean ($base_note) but push to $remote/$branch refused (non-fast-forward?) — not pushed";
        }
    } else {
        $summary = "clean ($base_note; push not requested)";
    }
    $db->update_gate($gid, pushed => $pushed, state => 'done',
                     finished_at => _now(), message => $summary);
    return { gate_id => $gid, run_id => $run_id, clean => $clean,
             pushed => $pushed, sha => $sha, message => $summary };
}

# ---- candidate: a repo's gate blocks on a tree built elsewhere -------------
#
# `gate` checks the candidate out in the real checkout and builds it in the
# real build area.  `candidate` leaves both alone: the caller (diaspora, a
# worktree of your own) has the candidate checked out in $src and built in
# $build, and the blocks run against that.  The result is what fails, for the
# caller to compare with what failed before; nothing is judged or pushed here.

# A directory like src_root() in which $repo and its build area are the
# candidate's and every other entry is the real one.  The harness finds all
# tools through src_root(), so a run with SV2GHDL_SRC_ROOT set to it tests the
# candidate.
sub shadow_root {
    my ($dir, $repo, $src, $build) = @_;
    my $real = src_root();
    require File::Path;
    File::Path::make_path($dir);
    opendir(my $dh, $real) or die "candidate: cannot read $real: $!\n";
    my %want = map { $_ => "$real/$_" } grep { !/^\.\.?$/ } readdir $dh;
    closedir $dh;
    $want{$repo} = $src;
    $want{ $BUILD_AREA{$repo} } = $build if $BUILD_AREA{$repo};
    opendir($dh, $dir) or die "candidate: cannot read $dir: $!\n";
    for my $e (grep { !/^\.\.?$/ } readdir $dh) {
        unlink "$dir/$e" if -l "$dir/$e" && !exists $want{$e};
    }
    closedir $dh;
    for my $e (sort keys %want) {
        my $link = "$dir/$e";
        next if -l $link && readlink($link) eq $want{$e};
        unlink $link if -l $link;
        symlink $want{$e}, $link or die "candidate: cannot link $link: $!\n";
    }
    return $dir;
}

# opts: repo, src, build, db, workdir, regress_bin, blocks (arrayref), filter,
# jobs, notes.  Returns { error } or { run_id, sha, total, failures => [..] }
# with one "block:test" per test that is neither pass nor xfail.
sub candidate {
    my (%o) = @_;
    my $repo = $o{repo} or return { error => "no repo" };
    my $blocks = ($o{blocks} && @{ $o{blocks} }) ? $o{blocks} : $REPO_BLOCKS{$repo}
        or return { error => "no blocks known for repo $repo" };
    require Cwd;
    my $src = defined $o{src} ? Cwd::abs_path($o{src}) : undef;
    return { error => "no source tree " . ($o{src} // '(--src)') }
        unless defined $src && -d $src;
    my $build;
    if ($repo eq 'VACASK') {
        # built inside its tree at home; a candidate's build is wherever it
        # is, and vamos is told so (VAMOS_VACASK_HOME, below)
        $build = defined $o{build} ? Cwd::abs_path($o{build}) : undef;
        return { error => "VACASK needs --build (the candidate's build tree)" }
            unless defined $build && -d $build;
    } elsif ($BUILD_AREA{$repo}) {
        $build = defined $o{build} ? Cwd::abs_path($o{build}) : undef;
        return { error => "$repo needs --build (its $BUILD_AREA{$repo})" }
            unless defined $build && -d $build;
    }
    my $root = shadow_root("$o{workdir}/root", $repo, $src, $build);
    my $sha = '';
    if (open(my $git, '-|', 'git', '-C', $src, 'rev-parse', '--quiet', '--verify', 'HEAD')) {
        $sha = <$git> // '';
        close $git;
        chomp $sha;
    }
    my $notes = $o{notes} // ("candidate $repo\@" . (substr($sha, 0, 12) || $src));
    my @cmd = ($o{regress_bin}, 'run', @$blocks, '--seq', '--db', $o{db}, '--notes', $notes);
    push @cmd, ('--filter', $o{filter}) if defined $o{filter} && length $o{filter};
    push @cmd, ('--jobs', $o{jobs}) if $o{jobs};
    my %env = (SV2GHDL_SRC_ROOT => $root);
    my $scratch;
    $env{VAMOS_VACASK_HOME} = $build if $repo eq 'VACASK';
    if ($repo eq 'xyce') {
        # Xyce compiles a PyMS device at run time against XYCE_SRC/XYCE_BUILD
        # (by default the real trees) and keeps it in /tmp/pyms_*_cache under a
        # key that does not know which Xyce it was built for.  A candidate gets
        # its own headers and, for each run, caches of its own: it must neither
        # load what another Xyce built nor leave its own for the installed one.
        $scratch = "$o{workdir}/pyms-$$";
        %env = (%env, XYCE_SRC => "$src/src", XYCE_BUILD => $build,
                PYMS_CACHE => "$scratch/hdl", PYMS_VAE_CACHE => "$scratch/vae");
        require File::Path;
        File::Path::make_path("$scratch/hdl", "$scratch/vae");
    }
    my ($rc, $out) = run_capture(\@cmd, log => "$o{workdir}/regress.log", env => \%env);
    File::Path::remove_tree($scratch) if defined $scratch;
    my ($run_id) = ($out // '') =~ /Run #(\d+)/;
    if (!defined $run_id || $rc != 0) {
        my ($why) = ($out // '') =~ /^(regress run: .*)$/m;
        return { error => $why // "regress run failed (rc $rc), see $o{workdir}/regress.log" };
    }
    my $db = Regress::DB->new(path => $o{db});
    my (@fail, %ran);
    my $total = 0;
    for my $b (@{ $db->block_summaries($run_id) }) {
        $ran{ $b->{block} } = 1;
        return { error => "block $b->{block} produced no results (exit "
                          . ($b->{exit_code} // '?') . "), run #$run_id" }
            if !$b->{total} || ($b->{exit_code} // 0) == 99;
        my $m = $db->block_results_map($run_id, $b->{block});
        $total += keys %$m;
        push @fail, map { "$b->{block}:$_" }
                    grep { $m->{$_} ne 'pass' && $m->{$_} ne 'xfail' } sort keys %$m;
    }
    for my $name (@$blocks) {
        return { error => "block $name did not run (not ready here?), run #$run_id" }
            unless $ran{$name};
    }
    return { run_id => $run_id, sha => $sha, total => $total, failures => \@fail,
             blocks => $blocks, root => $root };
}

# ---- per-repo build recipes (build-area; mirror the manual recipes) -------
sub build_repo {
    my ($repo, $jobs, $logdir) = @_;
    return build_iverilog($jobs, $logdir) if $repo eq 'iverilog';
    return build_nvc($jobs, $logdir)      if $repo eq 'nvc';
    return (0, "no build recipe for $repo");
}

sub build_iverilog {
    my ($jobs, $logdir) = @_;
    my $dir = repo_dir('iverilog');
    my $pfx = "$dir/_install";
    for my $step (
        # invoke via sh: the generated ./configure may lack +x after a fresh
        # checkout (it's untracked), which made `./configure` fail rc=126.
        [['sh', '-c', "cd '$dir' && sh ./configure --prefix='$pfx'"], 'configure'],
        [['sh', '-c', "cd '$dir' && rm -f version_tag.h"],         'verstamp'],
        [['sh', '-c', "cd '$dir' && smak -j$jobs"],                'smak'],
        [['sh', '-c', "cd '$dir' && make -j$jobs"],                'make'],
        [['sh', '-c', "cd '$dir' && make install"],                'install'],
    ) {
        my ($rc) = run_capture($step->[0], log => "$logdir/build-iverilog-$step->[1].log");
        return (0, "iverilog $step->[1] rc=$rc") if $rc != 0;
    }
    my ($vrc) = run_capture(["$pfx/bin/iverilog", '-V'], log => "$logdir/build-iverilog-V.log");
    return ($vrc == 0, $vrc == 0 ? 'ok' : 'iverilog -V failed');
}

sub build_nvc {
    my ($jobs, $logdir) = @_;
    my $bdir = src_root() . '/nvc-build';
    return (0, "no nvc-build dir") unless -d $bdir;
    # A stray .c/.h inside the VPATH build dir shadows ../nvc/src (2026-10-03:
    # a July copy of src/jit/jit-intrin.c silently built a stale intrinsics
    # table for two months). Only the flex outputs may live there.
    my @stray = grep { !m{/(lexer\.c|vlog-pp\.c)$} }
        split /\n/, `find '$bdir/src' '$bdir/thirdparty' -name '*.c' -o -name '*.h' -o -name '*.cpp' 2>/dev/null`;
    return (0, "stale source copies shadow the source tree in $bdir: @stray")
        if @stray;
    # smak first (per directive), then make -k to complete the VHDL libs
    run_capture(['sh', '-c', "cd '$bdir' && rm -rf lib"], log => "$logdir/build-nvc-clean.log");
    run_capture(['sh', '-c', "cd '$bdir' && smak -j$jobs"], log => "$logdir/build-nvc-smak.log");
    my ($mrc) = run_capture(['sh', '-c', "cd '$bdir' && make -k -j$jobs"],
                            log => "$logdir/build-nvc-make.log");
    # nvc's own build does not make the vamos co-simulation bridge, and the
    # `rm -rf lib` above removed it: every vcs-ams run then fails with
    # "libcosim_bridge.so not found" (2026-10-10, 51 e2e failures).
    my ($brc, $bwhy) = build_cosim_bridge($bdir, $logdir);
    return (0, $bwhy) unless $brc;
    my ($rrc) = run_capture(
        ['sh', '-c', "cd '$bdir' && BUILD_DIR=\$PWD NVC_LIBPATH=\$PWD/lib bin/run_regr wait1"],
        log => "$logdir/build-nvc-smoke.log");
    return ($rrc == 0, $rrc == 0 ? 'ok' : "nvc build smoke rc=$rrc make=$mrc");
}

# lib/libcosim_bridge.so beside nvc's library directory: vamos's vcs-ams loads it
# into VACASK/Xyce (vamos/backends/cosim.py abi_check names this recipe). Built
# to .new and moved into place, so a running simulation never sees a torn file.
sub build_cosim_bridge {
    my ($bdir, $logdir) = @_;
    my $src = src_root() . '/nvc/src/cosim_bridge.cpp';
    return (1, 'no cosim_bridge.cpp') unless -f $src;   # an nvc without the cosim patches
    my $cmd = "cd '$bdir' && c++ -O2 -shared -fPIC -I'" . src_root() . "/nvc/src' -I. "
            . "-o lib/libcosim_bridge.so.new '$src' && mv lib/libcosim_bridge.so.new lib/libcosim_bridge.so";
    my ($rc) = run_capture(['sh', '-c', $cmd], log => "$logdir/build-nvc-bridge.log");
    return ($rc == 0 && -f "$bdir/lib/libcosim_bridge.so", $rc == 0 ? 'ok' : "libcosim_bridge.so build rc=$rc");
}

# Resolve a repo's default branch: prefer origin/HEAD's target, else the first
# of master|main that exists on the remote, else 'main'.
sub default_branch {
    my ($dir, $remote) = @_;
    $remote ||= 'origin';
    my ($rc, $out) = run_capture(
        ['git', '-C', $dir, 'symbolic-ref', '--short', "refs/remotes/$remote/HEAD"]);
    if ($rc == 0 && defined $out) {
        chomp $out;
        $out =~ s{^\Q$remote\E/}{};
        return $out if length $out;
    }
    for my $b (qw(master main)) {
        my ($brc) = run_capture(
            ['git', '-C', $dir, 'show-ref', '--verify', '--quiet',
             "refs/remotes/$remote/$b"]);
        return $b if $brc == 0;
    }
    return 'main';
}

sub _fail {
    my ($db, $gid, $msg) = @_;
    $db->update_gate($gid, state => 'failed', finished_at => _now(), message => $msg);
    return { gate_id => $gid, clean => 0, pushed => 0, error => $msg };
}

sub _now { my @t = gmtime; sprintf("%04d-%02d-%02d %02d:%02d:%02d",
                                   $t[5]+1900,$t[4]+1,$t[3],$t[2],$t[1],$t[0]) }

1;
