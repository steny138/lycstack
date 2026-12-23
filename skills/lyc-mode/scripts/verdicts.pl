use strict;
use warnings;
use utf8;

my $criterion = qr/[*_`]*AC\d+(?:[–—~～-]\d+)?\b[*_`]*/;
my $dash      = qr/\s*[–—~～-]\s*/;
my $joiner    = qr/$dash|\s*(?:[,，、;；\/&+]|and\b|和|及)\s*/;
my $group     = qr/$criterion(?:$joiner$criterion)*/;
my $bullet    = qr/^[\s|>*+-]*(?:\d+[.)]\s+)?/;
my $note      = qr/(?:\s*(?:\([^)]*\)|（[^）]*）))?/;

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
    $rest =~ s/^([^\w<]*)fail\s*(?:→|->)\s*(?=pass)/$1/i;
    return (lc $1, $2) if $rest =~ /^[^\w<]*(pass|passed|unverified|fail)\b(?!-\w)(.*)/i;
    return (lc $1, $2) if $rest =~ /^[^\w<]*(failed|pending)\b(?=[*_`]*\s*(?:[—–→:：(（|.;；-]|$))(.*)/i;
    return ('unrecognized', $rest);
}

my (%listed, %verdict, $current);
my ($section, $verifying) = ('', 0);

sub note_unrecognized {
    my ($text) = @_;
    $verdict{$_} //= { word => 'unrecognized', evidence => \$text } for ids($text);
}

sub read_verify_line {
    my ($rest, $indent) = @_;
    my $shared = '';
    while ($rest =~ /(?:^|[,，、;；。.])\s*($group)$note(.*?)(?=[,，、;；。.]\s*$group|$)/g) {
        my ($named, $judged) = ($1, $2);
        my ($word, $text) = judge($judged);
        next if $word eq 'unrecognized';
        $shared .= $text;
        $current = { word => $word, evidence => \$shared, indent => $indent, ids => [ids($named)] };
        $verdict{$_} = $current for ids($named);
    }
    note_unrecognized($1) while $rest =~ /($group)/g;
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
        read_verify_line($2, $indent) if $verifying;
        next;
    }
    next unless $verifying;

    my $nested = $current && $indent > $current->{indent};
    ${ $current->{evidence} } .= "\n$line" if $nested;

    note_unrecognized($1) while $line =~ /~~(.*?)~~/g;
    $line =~ s/~~.*?~~//g;
    my ($named, $rest) = $line =~ /$bullet($group)$note(.*)/ or do { $current = undef unless $nested; next };
    my ($word, $text) = judge($rest);
    my $retold = $nested && $current->{word} =~ /^pass/ && "@{ $current->{ids} }" eq join ' ', ids($named);
    next if $retold || ($nested && $word eq 'unrecognized');
    $current = { word => $word, evidence => \$text, indent => $indent, ids => [ids($named)] };
    $verdict{$_} = $current for ids($named);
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
