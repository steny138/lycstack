use strict;
use warnings;
use utf8;

my $number    = qr/\d+(?:\.\d+)*(?:-?[A-Za-z]|[A-Za-z]{2})?(?![A-Za-z\d])/;
my $criterion = qr/[*_`]*AC$number(?:[–—~～-]$number)?[*_`]*/;
my $dash      = qr/\s*[–—~～-]\s*/;
my $joiner    = qr/$dash|\s*(?:[,，、;；\/&+]|and\b|和|及)\s*/;
my $group     = qr/$criterion(?:$joiner$criterion)*/;
my $bullet    = qr/^[\s|>*+-]*(?:\d+[.)]\s+)?(?:\[[ xX]\]\s+)?/;
my $note      = qr/(?:\s*(?:\([^)]*\)|（[^）]*）))?/;
my $separator = qr/[*_`]*\s*(?:[—–→:：(（|.。,，;；-]|$)/;
my $waiting   = qr/pending|待驗證|待確認/i;
my $settled   = qr/passed|pass|failed|fail|unverified|通過|失敗|未通過|不通過|未驗證|無法驗證/i;

my $none      = qr/^(?:none|no|n\/a|無|沒有|否|不適用|不是|不涉及|非單向門)\s*(?:$|[^\w\s-]|-\s)/i;
my $tested    = qr/(?<![A-Za-z])head[^\w\n]*[0-9a-f]{7,40}(?![0-9A-Za-z])/i;

my %english = (
    passed => 'pass', failed => 'fail',
    通過 => 'pass', 失敗 => 'fail', 未通過 => 'fail', 不通過 => 'fail',
    未驗證 => 'unverified', 無法驗證 => 'unverified', 待驗證 => 'pending', 待確認 => 'pending',
);

sub ids {
    my ($names, @ids) = @_;
    push @ids, span(lc $1, lc($2 // $1)) while $names =~ /AC($number)[*_`]*(?:$dash[*_`]*(?:AC)?($number))?/g;
    return @ids;
}

sub span {
    my ($first, $last) = @_;
    return $first .. $last if "$first$last" !~ /\D/;
    my ($base, $from) = $first =~ /^(\d+)([a-z])$/;
    return map { "$base$_" } $from .. $1 if $base && $last =~ /^$base([a-z])$/;
    return $first eq $last ? $first : ($first, $last);
}

sub field {
    my ($line, $name) = @_;
    return $line =~ /^\W*(?:$name)[*_`]*\s*[:：](.*)/i && filled($1) ? $1 =~ s/^\W+//r : undef;
}

sub filled {
    my ($text) = @_;
    $text =~ s/(?<!\()<(?![^>]*(?::\/\/|=))[^>]*>//g;
    return $text =~ /\w/;
}

sub claims_pass {
    my ($found) = @_;
    return 1 if $found->{word} eq 'pass' || $found->{word} eq 'passed';
    return $found->{word} eq 'unrecognized' && filled(${ $found->{evidence} }) && ${ $found->{evidence} } !~ /after deploy|部署後/i;
}

sub names { return join ', ', map { "AC$_" } sort { ($a =~ /^(\d+)/)[0] <=> ($b =~ /^(\d+)/)[0] || $a cmp $b } @_ }

sub judge {
    my ($rest) = @_;
    $rest =~ s/^([^\w<]*)(?:failed|fail|失敗|未通過|不通過)\s*(?:→|->|[,，]\s*then\b)\s*(?=pass|通過)/$1/i;
    if ($rest =~ /^([^\w<]*)($settled|$waiting)\b(?!-\w)(.*)/) {
        my ($before, $word, $text) = ($1, lc $2, $3);
        my $closed = $text =~ /^$separator/;
        return ($english{$word} // $word, $text, $closed || $before =~ /[—–→:：|-]/ ? 'verdict' : 'mention')
            if $closed || $word !~ /^(?:failed|pending)$/;
    }
    return ($english{ lc $2 } // lc $2, "$1$3", 'verdict')
        if $rest =~ /^(\s*\|.*?\|)[\s*_`]*($settled|$waiting)\b(?=$separator)(.*)/;
    return ($english{ lc $2 } // lc $2, "$1$3", 'label')
        if $rest =~ /^(.*[:：—–])[\s*_`]*($settled)\b(?=$separator)(?!\W*0\b)(.*)/;
    return ('unrecognized', $rest, '');
}

my (%listed, %verdict, $current);
my ($section, $verifying) = ('', 0);
my ($door, $acceptor, $accepting, $questioned) = ('', '', undef, 0);

sub note_unrecognized {
    my ($text) = @_;
    $verdict{$_} //= { word => 'unrecognized', evidence => \$text } for ids($text);
}

sub undecided {
    my ($id) = @_;
    return !$verdict{$id} || $verdict{$id}{word} =~ /^(?:pending|unrecognized)$/;
}

sub read_verdicts {
    my ($rest, $indent, $top) = @_;
    my ($shared, %read) = ('');
    while ($rest =~ /(?:^|[,，、;；。.])\s*($group)$note(.*?)(?=[,，、;；。.]\s*$group|$)/g) {
        my ($named, $judged) = ($1, $2);
        my $leads = $top && $-[0] == 0;
        my ($word, $text, $kind) = judge($judged);
        $shared .= $text;
        next if $word eq 'unrecognized';
        my $replaces = $kind eq 'verdict' || ($kind eq 'mention' && $leads);
        my @open = grep { $replaces || undecided($_) } ids($named) or next;
        $current = { indent => $indent, evidence => [\$shared] };
        $verdict{$_} = { word => $word, evidence => \$shared } for @open;
        @read{@open} = ();
    }
    return \%read;
}

sub add_evidence {
    my ($id, $text) = @_;
    my $known = $verdict{$id} // { word => 'unrecognized', evidence => \'' };
    my $evidence = ${ $known->{evidence} } . $text;
    $verdict{$id} = { word => $known->{word}, evidence => \$evidence };
    return \$evidence;
}

while (my $line = <>) {
    $line =~ s/\s+$//;
    if ($line =~ /^## (.*)/) {
        $section = $1;
        ($verifying, $current) = (1, undef);
        next;
    }
    $questioned ||= defined field($line, 'Four questions|四個問題|四問');
    if ($section =~ /^Contract/) {
        $door = field($line, 'One-way door|單向門') // $door;
        $line =~ s/~~.*?~~//g;
        $listed{ lc $1 } = 1 if $line =~ /$bullet[*_`]*AC($number)(.*)/ && filled($2);
        next;
    }
    next unless $section =~ /^Final Verification/ && $line =~ /\S/;

    my $indent = length(($line =~ /^(\s*)/)[0]);
    if ($line =~ /^\W*Acceptor\b/) {
        ($acceptor, $accepting, $current) = (field($line, 'Acceptor') // '', $indent, undef);
        next;
    }
    $accepting = undef if defined $accepting && $indent <= $accepting;
    $acceptor .= "\n$line" if defined $accepting;
    if ($line =~ /^\W*(Verify|Code review)\b[\s:：*]*(.*)/) {
        ($verifying, $current) = ($1 eq 'Verify', undef);
        next unless $verifying;
        my $rest = $2;
        read_verdicts($rest, $indent, 1);
        note_unrecognized($1) while $rest =~ /($group)/g;
        next;
    }
    next unless $verifying;

    my $nested = $current && $indent > $current->{indent};
    if ($nested) { $$_ .= "\n$line" for @{ $current->{evidence} } }

    note_unrecognized($1) while $line =~ /~~(.*?)~~/g;
    $line =~ s/~~.*?~~//g;
    my ($verdicts, $named, $rest) = $line =~ /$bullet(($group)$note(.*))/ or do { $current = undef unless $nested; next };
    my $read = read_verdicts($verdicts, $indent, !$nested);
    my @unread = grep { !exists $read->{$_} && !($nested && $verdict{$_}) } ids($named);
    my @evidence = map { add_evidence($_, $rest) } @unread;
    $current = { indent => $indent, evidence => \@evidence } unless $nested || %$read;
    note_unrecognized($1) while $rest =~ /[;；]\s*($group)/g;
}

my (@missing, @empty, @failed, @uncited);
for my $id (keys %listed) {
    my $found = $verdict{$id};
    push @missing, $id
        if !$found || $found->{word} eq 'pending' || ($found->{word} eq 'unrecognized' && !filled(${ $found->{evidence} }));
}
for my $id (keys %verdict) {
    my $word = $verdict{$id}{word};
    my $text = ${ $verdict{$id}{evidence} };
    if ($word =~ /^fail/) { push @failed, $id }
    elsif ($word =~ /^(?:pass|unverified)/ && !filled($text)) { push @empty, $id }
    elsif ($word =~ /^pass/ && $text !~ /`[^`]+`|\w\.[A-Za-z]|:\/\/|\/\w|\]\(|<img/) { push @uncited, $id }
}

my @passed   = grep { claims_pass($verdict{$_}) } keys %verdict;
my $accepted = $acceptor =~ $tested && $acceptor !~ $none;

print "problem: Contract does not say whether this change is a one-way door, so fill its One-way door line\n" if %listed && $door eq '';
print "problem: one-way door ($door) but the Acceptor line does not read `<agent>, head <commit>`, so run an acceptor, or record ",
    names(@passed), " as `unverified: no independent acceptor`, or start the door line with `none:` when it is not one\n"
    if @passed && $door ne '' && $door !~ $none && !$accepted;
print 'problem: no verdict for ', names(@missing), "\n" if @missing;
print 'problem: no evidence after the verdict of ', names(@empty), "\n" if @empty;
print 'problem: ', names(@failed), " failed, so reopen the task that fixes it, or mark that task blocked when the user must decide\n" if @failed;
print "warning: no answer on a Four questions line\n" if %listed && !$questioned;
print 'warning: the pass of ', names(@uncited), " names no command, file:line, or artifact\n" if @uncited;
