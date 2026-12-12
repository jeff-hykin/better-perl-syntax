# "if", "while" and "for" behind a statement, which have no block, and the ones that start a statement.
sub stop { $_[0]->go if $_[0]->{running} }
sub skip { return 1 if ($done) }
sub show { print $_ for @lines }
my %after = ( key => 1 );

print $_ for 1 .. 3;
next if $hash{$name}{size} and $hash{key};
return $value
  if $hash{$name}{size};
for (@lines) {
    return 0
      if ( not $_ )
}
PARAM: { do { $count++ } while ( $count < 3 ) }

if ($done) { return 1 }
elsif ( $count > 1 ) { $count-- }
else { $count++ }
for my $line (@lines) { print $line }
for $line (@lines) { print $line }
for ( my $i = 0; $i < 3; $i++ ) { print $i }
LINE: while ( my $line = <$handle> ) { next LINE if not $line }
my $last = 1;
