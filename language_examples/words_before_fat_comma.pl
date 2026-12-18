# Words that "=>" quotes, including keywords, builtins and quote-like operators, and things it doesn't quote.
my %words = (
    name  => 1,
    if    => 2,
    undef => 3,
    -and  => 4,
    -e    => 5,
    print=>6, q => 7, m => 8, s => 9, sub => 10,
);
has state => ( is => "ro" );
use constant DEBUG => 0;
my @not_quoted = (
    1         => 1,
    $name     => 2,
    &name     => 3,
    Foo::Bar  => 4,
    $foo->if  => 5,
);
if ($name) { return 1 }
