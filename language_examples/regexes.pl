# Regexes have the same colors in /.../, m, qr and s.
$text =~ /^(a|b)\1\.$/;
$text =~ m/^(a|b)\1\.$/i;
my $regex = qr/^(a|b)\1\.$/x;
$text =~ s/^(a|b)\1\.$/$1\n/g;

# groups, classes, quantifiers and escapes
$text =~ m/(?:a)(?=b)(?<!c)(?<name>d)(?i)(?i:e)\k<name>\g{1}/;
$text =~ m/[^a-f\d\-.][[:alpha:]$name][]x]\p{L}\x{2028}\cA\A\b\z/;
$text =~ m/a*b+?c{2,3}d{4}e.f{g/;

# variables, and "$" at the end of something
$text =~ m/$name ${name} @list $hash{key} $$ref(a$|b$)c$/;
$text =~ m'^$name$';

# other delimiters
$text =~ m{^(\w{2,3})/{1}\{$}xms;
$text =~ m(^(a)(b)$)i;
$text =~ m[^[a-z]\d+$];
$text =~ m<^(?<name>a)$>;
$text =~ m,^/a,; $text =~ m#^/a#; $text =~ m !^/a!;
$text =~ s,^/,,; $text =~ s|a|b|; $text =~ s'a$'$b';
$text =~ s{^(a)}{$1}; $text =~ s{a} [b]g; $text =~ s(a)/b/;
my @found = grep {m/a/} map {s/a/b/r} @list;

# several lines
$text =~ m{
    ^ (a|b) [(] # it's a comment with a bracket (
    $
}x;
$text =~ m/
    ^ (a|b) [(] # another one, with [
    $
/x;
$text =~ s/
    ^ (a|b) \1
/$1 $name/x;
$text =~ s{
    ^ (a|b) \1
}
{$1 $name}x;

# rarer delimiters, which only count with several lines when they are behind a "=~"
$text =~ m;
    ^ (a|b)
;x;
$text =~ s,
    ^ (a|b)
,$1,x;
my ($a) = $text =~
    m:^(a): or $text =~ s:a:b:;

# brackets on the line after the operator
$text =~ m
    {^ "a" }x;
$text =~ s
    {^ "a" }
    {'b'}x;
$text =~ s
    [^ (a) ]   # comment
    [ $1 ? "b" : 'c' ]ex;

# other delimiters on the line after the operator
$text =~ s
    !a!b!g;
$text =~ s
    /(a)/$1 . "b"/e;

# no regexes
my %letters = ( s => 1, m => 2, y => $hash{s} + $hash{m} );
$object->s(1) / $object->m(2);
if ( -s $file ) { print $s / $m / $y }
