# tr and y have the same colors with all delimiters, like s///, and their modifiers have one, too.
$count = tr/a-z//; tr/a-z//cd; y/a/b/; $text =~ tr/a-z/A-Z/r;
$text =~ tr!/!,!; $text =~ tr,/,!,; $text =~ tr '/'!'; $text =~ tr#/#\##;
$text =~ tr{a}{\}}d; $text =~ tr[a-z] [A-Z]; $text =~ tr<a><b>; $text =~ tr(a)(b)r; $text =~ tr{a}/b/;
$text =~ tr{"a-z}
           {'A-Z}d;
$text =~ tr
    ["a-z]
    ['A-Z];
$text =~ tr
    /a-z/A-Z/;

# no transliterations
my %point = ( y => 1, x => 2, tr => 3 );
print $point{y}, $y, $object->y(1);
