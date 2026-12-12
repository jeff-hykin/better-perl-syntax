# escaped delimiters in q strings
my $cruft = q{])\},.'";};
my @all = ( q(a\)b), q[a\]b], q<a\>b>, q/a\/b/, q!a\!b!, q{a {b} c}, q{a\\} );
my $after = 1;

# brackets on the line after the operator
my $raw = q
    {a $b};
my $text = qq
    {a $b};
my @words = qw
    ( a b );
