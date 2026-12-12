# Prototypes are colored like strings, because their sigils are a code for the arguments, though they look like the variables $) and $; elsewhere.
sub pair($$) { return "a" }
sub first :prototype($@) { return "a" }
sub add ($$;$) { return "a" }
sub each_of(&@);
sub merge (\%\[$@%];$) { return "a" }
sub read_line(*;_+) { return "a" }
my $code = sub (&;@) { return "a" };
sub none() { return "a" }

# signatures, also with parameters without a name
sub area ($width, $height = $width * 2, @) { return "a" }
sub third ($, $, $name, $=) { return "a" }
method name () { return "a" }
$x = "a";
