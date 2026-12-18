# Postfix dereferences, which are colored by the type of what they return.
push $x->@*, $x->@[ 0, 1 ], $x->@{ "a", "b" };
my %copy = ( $x->%*, $x->%[ 0, 1 ], $x->%{ "a", "b" } );
print $x->$*, $x->$#*, $x->{list}[0]->@*, $x->method->%*;
for my $item ( $x->{list}->@* ) { print $item }
my $area = $x->{width} * $x->{height} % $x->[0];

# arrays and scalars interpolate, hashes don't
print "$x->@* $x->@[ 0, 1 ] $x->@{a} $x->$#* $x->%* me@example.com";
