# Package names and "use" lines, also in the middle of a line or with a comment in between.
package Foo;
package # hide this from PAUSE
    Foo::Bar;
package Foo::Bar 1.2 { $x = 1 }
{ package Foo::Baz; sub new { return 1 } }
{ package flock; use warnings::register }
BEGIN { use Foo sub { 1; 2 } } $x = 1;
use Foo { a => 1 }, 'b';
Internals'SvREFCNT $$glob; print Foo'Bar'baz(), 'string';

# neither of them
my %options = ( package => 1, used => 2 );
$options{package} = $object->package; reuse 5; $use 5;
$x = 1;
