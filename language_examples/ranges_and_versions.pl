# Ranges of numbers, and versions.
for my $i ( 1..10, 0..$#list, 1 .. 3, 0..LIMIT, 1...5, $x..2, 1.5..2.5 ) { print $i }
my $number = 1.5 . .5 . 1.e3 . 1_000.25;
my $small = 1_000.5e-3 + 1e+3 + 0x1p-3 - 2;
my $mode = 0o755 + 0O17 + 0755 + 0b1010;

use v5.36;
use 5.010_001;
no 5.042;
use Foo::Bar v1.2.3 qw( first );
die "too old" if $^V lt v5.21.7 or $] < 5.010;
my %versions = ( v1 => v1.2 );
