package Point;
use Moose;

extends "Shape";
extends 'Shape', 'Other';
with 'Role::Movable' => { -excludes => "move" };
with qw(Role::Named Role::Colored);

has name => (is => "ro", isa => "Str", required => 1);
has 'size' => (is => 'rw');
has [qw(x y)] => (is => "ro");
has $attribute => (is => "ro");
has _cache => (is => "lazy");
    requires qw(draw);
    requires 'paint';

before move => sub { 1 };
after 'move' => sub { 1 };
around BUILDARGS => sub { 1 };
override draw => sub { super() };
augment draw => sub { inner() };

subtype 'Positive', as 'Int', where { $_ > 0 };
coerce 'Positive', from 'Str', via { length };
enum 'Color' => [qw(red green)];

role Point::Movable {
    requires "move";
}

# the same names used for other things
my %options = (
    has => 1,
    with => 2,
    before => "now",
    after  => "later",
    role => "admin",
    requires => $module,
    enum => [1, 2],
);
print $options{with}, $options{before}, has("x"), before($x), $object->has("x");
my ($before, @after) = (with($x), after($x));
has($x);
with($x);
before($x, $y);
$role->requires('paint');
sub with { 1 }
sub has { 1 }
My::has 'name';
