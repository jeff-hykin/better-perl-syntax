# Words that the braces of a hash subscript quote, including keywords, and words in blocks, which are code.
my $value = $hash{key} + $hash{ key } + $hash{-key} + $hash{if} + $hash{s} + $hash{y}{q}[0]{m};
$object->{print} = $object->{for}->{while}{sub};
$$reference{key} = ${$reference}{key};
my @slices = ( @hash{key}, $object->@{key}, @{$object}{key} );
print $ENV{PATH}, $+{name}, $!{ENOENT}, $^H{feature};
print $Foo::Bar::{VERSION}, $::{"_<$file"}, @Foo::{qw( new DESTROY )};
print @^H{qw( a b )}, $ {$reference}{key}, @ {$list}, "$ {not_a_variable}";
return $value if $hash{if}{unless};
if ( $hash{key}{other} ) { $hash{else} = 1 }

# not quoted
my @not_quoted = ( $hash{1}, $hash{$name}, $hash{"key"}, $hash{name()}, $hash{+shift}, $hash{Foo::Bar} );
my @last = map { lc } @{names};
sub first { shift }
