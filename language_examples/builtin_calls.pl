binmode(STDOUT);
open(my $fh, "<", $file) or die("cannot open $file");
print("done") if defined($fh) and (not($quiet));

foreach (1 .. 3) {
    next unless ($_ > 1);
}

my_function(1);
$object->method(1);

return();
exit(0);
