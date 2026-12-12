# The second part of s///e is code, while that of s/// is text.
$text =~ s/(a)/uc($1) . "x"/e;    # "x"
$text =~ s/(\w+)/exists $map{$1} ? $map{$1} : "?"/gex;
$text =~ s{(a)}{uc($1) . { a => 1 }->{a}}ge; $text =~ s{(a)}(uc($1) . "x")gee; $text =~ s{(a)}/uc($1) . "x"/ge;
$text =~ s/(a)/uc($1) . "x"/g; $text =~ s{(a)}{uc($1) . "x"}g;

# with several lines
$text =~ s{(a)}{
    my $name = $1; # it's a comment
    if ($map{$name}) { $name = uc $name }
    $name;
}ge;
$text =~ s/(a)/
    my $name = $1;
    uc($name) . "x"
/gex;
$text =~ s/
    (a)
/uc($1)/xe;
$text =~ s{
    (a)
}{uc($1)}xe;
s,(&)(#?\w+;)?,
  $2 ? $1 . $2 : '&amp;',eg;
$text =~ s/
    %(\w)
  /
    ($self->can("format_$1") || sub { $1 })->($self);
  /gex;
$text =~ s!
    (\w+)
! $1 ? lc($1) : "" !egx;
$text =~ s/
    (\w+)
/<$1>/gx;
$text = "done";
