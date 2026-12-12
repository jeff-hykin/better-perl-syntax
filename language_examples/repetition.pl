# The repetition operator "x", in front of numbers, variables and brackets, and other things named "x".
print "-" x 80;
print "-" x80, "-" x 1_000, "-" x $width;
print "-" x ( $width - 2 ), "\n", "-" x($width);
my @list = (0) x 4;
@list = ( 0, 1 ) x (3);
$line x= 2;
$char x $count;

x(1);
my %point = ( x => 1, y => 2 );
print $point{x}, $point->x, $point->x(2);
sub x { 1 }
