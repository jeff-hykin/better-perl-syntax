$opts->{'mockurl'} =~ s{^https}{http} if $opts->{'http'};

#----- clear out test directory -----
rmtree($opts->{'jobdir'});

my $foo = "stuff to change";
if ($foo =~ s{change$}{celebrate}) {
    # this should be highlighted like a comment
    print $foo;
}

# more substitutions with brackets
$foo =~ s{a}{b}g and print 1;
$foo =~ s(a)(b) for 1 .. 3;
$foo =~ s[a] [b] if $foo;
$foo =~ s<a><b> || print 2;
$foo =~ s{a} 'b' if $foo;
$foo =~ s{a}
         {b} if $foo;
$foo =~ s{a}  # a comment
         {b}x if $foo;
my @changed = map { s{a}{b}r } @list;
my $last = 1;
