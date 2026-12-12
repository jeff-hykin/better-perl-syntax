# Subs with an "&" in front, and other uses of "&".
&first;
&first(1);
my @subs = ( \&first, \&Foo::bar, \&time, \&::main );
goto &Foo::import if defined &first and exists &s;
sub next { &_private }

my $bits = $x & $y &$z & MASK &mask;
$bits &= 0xFF if $x && $y &&$z;
&$code(1);
&{ $code }(2);
goto &$code if defined &$code or $x &$y;
push @subs, \&$code, \&{"Foo::$name"}, &$$code_ref;
print $fh &header(); print STDERR &name;
my @mx = grep { $_->{mx} } &records(@list), $h{x} & $mask;
