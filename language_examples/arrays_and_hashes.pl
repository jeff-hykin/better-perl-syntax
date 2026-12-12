# Arrays, hashes and scalars get scopes of their own, which follow the sigil.
use strict;
use warnings;

my $scalar = 1;
my @array  = ( 1, 2, 3 );
my %hash   = ( key => 1 );
my ( $first, @rest ) = @array;
our ( @exported, %registry );

# elements are scalars
my $element = $array[0] + $hash{key};

# slices
my @array_slice = @array[ 0, 1 ];
my @hash_slice  = @hash{qw( key other )};
my %pairs       = %hash{key};

# the last index belongs to the array
my $last = $#array;

# references
my $array_ref = \@array;
my $hash_ref  = \%hash;
push @$array_ref, $#$array_ref;
my @keys = keys %$hash_ref;

# package variables
push @Foo::Bar::list, %Foo::Bar::map;
print "$ENV{PATH} @ARGV\n" if %ENV and @INC;

# scalars and arrays interpolate
print "$scalar @array\n";
