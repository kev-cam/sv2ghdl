package Regress::Wave;
# Results to waves, through the Super-VCD index (surfer-ams libsvcd,
# svcd_index.h).  Only when SVCD_INDEX is set (unix:/path or host:port of a
# Valkey or Redis); index trouble is reported once and never fails a run.
#
# Each block runs with SVCD_RUN_PREFIX=regress/<workdir>/<block>, so a store
# a test writes registers as run <prefix>/<store name>.  After the block,
# each result goes to wdb:run:<prefix>/<test>: result, message, log, block,
# and fail_time when the message has an nvc or GHDL report time.  Then
# `svcd find --failed regress/` lists the failures with the command that
# opens a test's waves at its failure time (when the store is named after
# the test, as nvc's tests do).
use strict;
use warnings;
use File::Basename qw(basename);
use IO::Socket::INET;
use IO::Socket::UNIX;

my $warned;

sub enabled { defined $ENV{SVCD_INDEX} && length $ENV{SVCD_INDEX} }

sub prefix {
    my ($workdir, $block) = @_;
    return 'regress/' . basename($workdir) . "/$block";
}

# The simulation time in a failure message: nvc "** Failure: 12ns+3:",
# GHDL "@12ns:(assertion error)"
sub fail_time {
    my $m = shift // return;
    return "$1$2" if $m =~ /\*\* (?:Failure|Error|Fatal): (\d+(?:\.\d+)?)\s*([fpnum]?s)\b/;
    return "$1$2" if $m =~ /\@(\d+(?:\.\d+)?)([fpnum]?s):\(/;
    return;
}

sub _warn {
    my $msg = shift;
    return if $warned++;
    warn "regress: index $ENV{SVCD_INDEX}: $msg; results are in the DB only\n";
}

sub _connect {
    my $a = $ENV{SVCD_INDEX};
    if ($a =~ m{^unix:(?://)?(.+)$}) {
        return IO::Socket::UNIX->new(Type => SOCK_STREAM(), Peer => $1, Timeout => 2);
    }
    $a =~ s{^(?:redis|valkey|tcp)://}{};
    $a =~ s{/.*$}{};
    my ($h, $p) = $a =~ /^(.*):(\d+)$/ ? ($1, $2) : ($a, 6379);
    $h = '127.0.0.1' if $h eq '';
    return IO::Socket::INET->new(PeerAddr => $h, PeerPort => $p, Proto => 'tcp', Timeout => 2);
}

sub _cmd {
    my @a = map { defined $_ ? "$_" : '' } @_;
    my $s = '*' . scalar(@a) . "\r\n";
    for (@a) {
        utf8::encode($_) if utf8::is_utf8($_);
        $s .= '$' . length($_) . "\r\n$_\r\n";
    }
    return $s;
}

# Read one reply; returns its error text for '-', else undef
sub _reply {
    my $sock = shift;
    my $line = <$sock>;
    die "connection closed\n" unless defined $line;
    my ($t, $v) = $line =~ /^(.)(.*)\r\n$/ or die "bad reply\n";
    return $v if $t eq '-';
    if ($t eq '$' && $v >= 0) { my $b; read($sock, $b, $v + 2) == $v + 2 or die "short reply\n"; }
    if ($t eq '*' && $v > 0) { _reply($sock) for 1 .. $v; }
    return;
}

# Send commands (array refs) in one go; returns how many failed
sub send_cmds {
    my @cmds = @_;
    return 0 unless @cmds;
    my $bad = 0;
    my $ok = eval {
        my $sock = _connect() or die "cannot connect: $!\n";
        $sock->autoflush(1);
        local $SIG{ALRM} = sub { die "timed out\n" };
        alarm(30);
        print $sock join('', map { _cmd(@$_) } @cmds);
        for (@cmds) { my $e = _reply($sock); $bad++ if defined $e; }
        alarm(0);
        close $sock;
        1;
    };
    if (!$ok) { _warn($@ =~ s/\s+$//r); return scalar @cmds; }
    _warn("$bad commands refused") if $bad;
    return $bad;
}

# After a block: its results, and a summary on the block's own run
sub record {
    my (%a) = @_;    # prefix, block, results, summary, shas
    return unless enabled();
    my $now = time;
    my @c;
    for my $r (@{ $a{results} || [] }) {
        my $run = "$a{prefix}/$r->{test_name}";
        my $key = "wdb:run:$run";
        my $msg = $r->{message} // '';
        $msg = substr($msg, 0, 1000);
        push @c, ['ZADD', 'wdb:runs', 'NX', $now, $run],
                 ['HSETNX', $key, 'start', $now],
                 ['HSET', $key, 'kind', 'test', 'block', $a{block}, 'test', $r->{test_name},
                  'result', $r->{status} // 'error', 'message', $msg,
                  'log', $r->{log_path} // '', 'duration_ms', $r->{duration_ms} // ''];
        my $ft = fail_time($msg);
        push @c, defined $ft ? ['HSET', $key, 'fail_time', $ft] : ['HDEL', $key, 'fail_time'];
    }
    my $s = $a{summary} || {};
    my $key = "wdb:run:$a{prefix}";
    push @c, ['ZADD', 'wdb:runs', 'NX', $now, $a{prefix}],
             ['HSETNX', $key, 'start', $now],
             ['HSET', $key, 'kind', 'block', 'block', $a{block},
              'result', ($s->{fail} || $s->{error}) ? 'fail' : 'pass',
              'message', sprintf('%d tests: %d pass, %d fail, %d error, %d skip',
                                 map { $_ // 0 } @$s{qw(total pass fail error skip)})];
    for my $repo (sort keys %{ $a{shas} || {} }) {
        push @c, ['HSET', $key, "sha_$repo", $a{shas}{$repo}{sha} // ''];
    }
    send_cmds(@c);
}

1;
