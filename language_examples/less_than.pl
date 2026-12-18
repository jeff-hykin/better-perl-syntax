# "<" as a comparison after brackets, and as the start of a read from a file handle.
die "too old" if ( $] < 5.010 );
my $is_short = length($name) < 8;
my $is_low = ( $list[0] < 1 or $hash{size} < $limit or $hash{size} <$limit );
while ( my $line = <$handle> ) { print $line }
my $answer = <STDIN>;
my @lines = (<>);
my @files = (<*.c *.h>);
print <$handle>; print <*.c>; return scalar <STDIN>;
print while <$handle>; print until <STDIN>; $found = 1 if <$handle>; $diff++ if $_ ne <$handle>;
my $is_low_key = $hash{if} < 5 and $count > 3;
my $content = do {
    local $/;
    <$handle>;
};
