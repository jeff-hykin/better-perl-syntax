# Most of the colors on one screen, to look over in the editor after a change. It isn't meant to run.
package Fruit::Salad;    # comments keep "strings", $variables and if in one color
use v5.42; use List::Util qw( first sum );
use constant { DEBUG => 0, LIMIT => 1_000.5e-3, MASK => 0xFF | 0b1010 & 0755 };
extends "Shape";
has name => ( is => "ro", isa => 'Str', default => sub { "kiwi" } );
our ( $VERSION, @ISA, %registry ) = ( "1.0", "Exporter", with => 1, class => 2, -try => 3, Foo::Bar => 4, %+, %$defaults );

class Point::Colored :isa(Point) {
    field $color :param = "red";
    method paint ( $new_color, $count = 3, @rest ) { $color = $new_color; return __CLASS__ }
}
BEGIN { $| = 1; $0 = "salad"; local $, = $/; local $^W = undef }

sub total :lvalue ( $self, %args ) {
    my ( $_private, @_queue, %_cache ) = ( $self->{_private}, $args{if}{"print"}, @{ $args{list} }, @_, shift );
    LINE: while ( my $line = <$handle> ) { next LINE if $line =~ /^\s*[^#\w-]+(a|b)\1\.$/ or not length $line }
    return $self->{items}[-1]->@*
      if $#_queue > $_ && %$_private;
}

try { risky( \%registry, __PACKAGE__ ) }
catch ($error) { warn $error if $error isa My::Error and !$ENV{QUIET} }

if ( $] < 5.010 ) { die "too old: $]" } elsif ( -e $0 ) { exit 1 } else { $count++ }
for my $i ( 0 .. $#ARGV ) { print STDERR "$i: $ARGV[$i] ${name} @names[ 0, 1 ] 100% %d\t\x41\n" }
$fh->print("x"); $hash->keys; Foo::Bar->y(2); &call; print("x"); keys(%hash); with($x);
my $math = ( $x**2 + $y %$z - $list[0]%3 ) / 4 <=> length($name) < 8 || $hash{size} <$limit | ~$bits << 1;
my ( $answer, @files ) = ( <STDIN>, <*.c *.h>, qw/ a b /, q(it's), qq{$x and \$y}, `ls $dir` );
print "-" x $width, 'it\'s' if any { abs($_) > 1 } @numbers and $name eq "some" ? 1 : 0;

my $regex = qr{ ^ (?: \b[^a-f\d_]{2,5} | \$ )+? (\w) \1 (?=x) $ }x;
$text =~ s/(\w+)\s*=\s*"$name"/$1: \u$2/gi; ( my $copy = $& . $+ ) =~ tr/a-z/A-Z/; $text =~ m/[^\d]\.$/;
my @names = sort { $a cmp $b } map { $_->{name} } grep { $_ !~ /^kiwi$/i } values %salad;
print <<"END";
Cut $count and stir the @fruits.\n
END
print <<'RAW';
Cut $count and stir the @fruits.\n
RAW

=head1 Fruit Salad

Serve B<cold>, with I<love> and C<cream>, see L<perlfunc>.

=cut

__DATA__
apples 2
