# The operators "?", ":", "\" and "~", and other things with a colon.
my $value = $x ? \$y : ~$z;
my $size = $x ?1:2;
print $count == 1 ? "kiwi" : $count ? "kiwis" : "none";
my @references = ( \@list, \%hash, \"text", \( my $new ), \&Foo::bar );
$bits &= ~$mask if @list ~~ $x and $x !~ $y;

LINE: while (1) { next LINE }
my $name = Foo::Bar->name($::x) ? Foo::Bar::baz() : ::main();
sub first : lvalue { $value }
