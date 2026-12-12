# The filehandle _ behind file tests and stat, and the words that only look like it.
my $size = -s _;
print STDERR "big\n" if -f _ && -x _ and -f -w _;
my @info = stat _;
my @link = lstat( _ );
my $other = $_ . _private() . $object->_;
