# "use" lines, whose arguments are normal code.
use strict;
use 5.010;
use Foo::sort;
use Foo::Bar 1.23 ( "name", option => 1 );
use List::Util qw( first sum );
use Scalar::Util qw/ blessed weaken /;
use vars qw( $VERSION @ISA );
use constant NAME => "value";
use constant OLD_PERL => ( $] < 5.010 );
use constant {
    ONE => 1, # a comment; not the end
    LIST => [ 2, 'three' ],
};
use overload "==" => sub { my $self = shift; $self->{if} }, fallback => undef;
my $after = 1;
