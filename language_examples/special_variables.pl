# Special variables with longer names, and the ones that look like them.
my $warnings = ${^WARNING_BITS} || "${^GLOBAL_PHASE} $^W";
print $::name, $main::name, $a::name, "$::name $a::name", $a, $:, "$a: $b";
my @starts = ( @-, $-[0], $+[0], @+{ 1, 2 }, $+{name}, $-, $#+, $#- );
print for keys %::, keys %main::, keys %Foo::;
my $rest = $size % $count;
$::{name} = $a ? $b : $_;
