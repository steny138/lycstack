use strict;
use warnings;
use utf8;

my $criterion = qr/[*_`]*AC\d+(?:[–—~～-]\d+)?(?![A-Za-z\d])[*_`]*/;
my $dash      = qr/\s*[–—~～-]\s*/;
my $joiner    = qr/$dash|\s*(?:[,，、;；\/&+]|and\b|和|及)\s*/;
my $group     = qr/$criterion(?:$joiner$criterion)*/;
my $bullet    = qr/^[\s|>*+-]*(?:\d+[.)]\s+)?/;
my $note      = qr/(?:\s*(?:\([^)]*\)|（[^）]*）))?/;
my $separator = qr/[*_`]*\s*(?:[—–→:：(（|.。;；-]|$)/;

my %english = (
    passed => 'pass', failed => 'fail',
    通過 => 'pass', 失敗 => 'fail', 未通過 => 'fail', 不通過 => 'fail',
    未驗證 => 'unverified', 無法驗證 => 'unverified', 待驗證 => 'pending', 待確認 => 'pending',
);

sub ids {
    my ($names, @ids) = @_;
    push @ids, $1 .. ($2 // $1) while $names =~ /AC(\d+)[*_`]*(?:$dash[*_`]*(?:AC)?(\d+))?/g;
    return @ids;
}

sub filled {
    my ($text) = @_;
    $text =~ s/(?<!\()<(?![^>]*(?::\/\/|=))[^>]*>//g;
    return $text =~ /\w/;
}

sub names { return join ', ', map { "AC$_" } sort { $a <=> $b } @_ }

sub judge {
    my ($rest) = @_;
    $rest =~ s/^([^\w<]*)(?:fail|失敗|未通過|不通過)\s*(?:→|->)\s*(?=pass|通過)/$1/i;
    my ($before, $word, $text) = $rest =~ /^([^\w<]*)(pass|passed|unverified|fail|通過|失敗|未通過|不通過|未驗證|無法驗證|待驗證|待確認)\b(?!-\w)(.*)/i;
    ($before, $word, $text) = $rest =~ /^([^\w<]*)(failed|pending)\b(?=$separator)(.*)/i unless $word;
    return ('unrecognized', $rest, 0) unless $word;
    return ($english{ lc $word } // lc $word, $text, $before =~ /[—–→:：|-]/ || $text =~ /^$separator/);
}

my (%listed, %verdict, $current);
my ($section, $verifying) = ('', 0);

sub note_unrecognized {
    my ($text) = @_;
    $verdict{$_} //= { word => 'unrecognized', evidence => \$text } for ids($text);
}

sub replaces_or_fills_gap {
    my ($id, $structured) = @_;
    return $structured || !$verdict{$id} || $verdict{$id}{word} =~ /^(?:pending|unrecognized)$/;
}

sub read_verdicts {
    my ($rest, $indent) = @_;
    my $shared = '';
    while ($rest =~ /(?:^|[,，、;；。.])\s*($group)$note(.*?)(?=[,，、;；。.]\s*$group|$)/g) {
        my ($named, $judged) = ($1, $2);
        my ($word, $text, $structured) = judge($judged);
        $shared .= $text;
        my @open = $word eq 'unrecognized' ? () : grep { replaces_or_fills_gap($_, $structured) } ids($named) or next;
        $current = { word => $word, evidence => \$shared, indent => $indent };
        $verdict{$_} = $current for @open;
    }
}

while (my $line = <>) {
    $line =~ s/\s+$//;
    if ($line =~ /^## (.*)/) {
        $section = $1;
        ($verifying, $current) = (1, undef);
        next;
    }
    if ($section =~ /^Contract/) {
        $line =~ s/~~.*?~~//g;
        $listed{$1} = 1 if $line =~ /$bullet[*_`]*AC(\d+)\b(.*)/ && filled($2);
        next;
    }
    next unless $section =~ /^Final Verification/ && $line =~ /\S/;

    my $indent = length(($line =~ /^(\s*)/)[0]);
    if ($line =~ /^\W*(Verify|Code review)\b[\s:：*]*(.*)/) {
        ($verifying, $current) = ($1 eq 'Verify', undef);
        next unless $verifying;
        my $rest = $2;
        read_verdicts($rest, $indent);
        note_unrecognized($1) while $rest =~ /($group)/g;
        next;
    }
    next unless $verifying;

    my $nested = $current && $indent > $current->{indent};
    ${ $current->{evidence} } .= "\n$line" if $nested;

    note_unrecognized($1) while $line =~ /~~(.*?)~~/g;
    $line =~ s/~~.*?~~//g;
    my ($verdicts, $named, $rest) = $line =~ /$bullet(($group)$note(.*))/ or do { $current = undef unless $nested; next };
    unless ($nested) {
        $current = { word => 'unrecognized', evidence => \$rest, indent => $indent };
        $verdict{$_} = $current for ids($named);
    }
    read_verdicts($verdicts, $indent);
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

print 'problem: no verdict for ', names(@missing), "\n" if @missing;
print 'problem: no evidence after the verdict of ', names(@empty), "\n" if @empty;
print 'problem: ', names(@failed), " failed, so reopen the task that fixes it, or mark that task blocked when the user must decide\n" if @failed;
print 'warning: the pass of ', names(@uncited), " names no command, file:line, or artifact\n" if @uncited;
