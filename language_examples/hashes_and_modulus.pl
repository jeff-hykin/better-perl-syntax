# The sigils of dereferences, and "%" as a hash sigil, as the modulus operator and as plain text.
use strict;
use warnings;
use vars qw($VERSION %Registry @List);

my ( $number, $divisor, @list ) = ( 7, 3, 1 );
my %hash = ( key => 1 );

# modulus
my $spaced        = $number % $divisor;
my $half_spaced   = $number %$divisor;
my $unspaced      = $number%$divisor;
my $digit         = $number%2 + $number %3 + $number%10;
my $after_parens  = ( $number + 1 ) %$divisor;
my $after_element = $list[0]%$divisor;
my $is_odd        = @_%2;
my $dereferenced  = $number %${ \$divisor };
$number %= 3;

# hashes
my @keys  = ( keys %hash, keys %$hash_ref, keys %_ );
my @pairs = map { $_ } %hash;
my %merged = ( %hash, %$hash_ref, %{ $object->{args} } );

# dereferences
my @items = @{ $object->{items} };
my $last  = $#{ $object->{items} };
my $value = ${ $object->{value} };
my @names = map { $_->{name} } %{$hash_ref};

# hashes don't interpolate
printf "%s has %d of %$number items, about %.1f%%\n", @list;
print "$number %hash @{[ scalar @list ]}\n";
print <<"END";
%hash and %s stay as they are, $number and @list don't
END
print "matched" if /^%s $number/ or m{%hash};
