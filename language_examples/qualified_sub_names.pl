# The package is part of the sub's name, not an attribute.
sub Some::Package::pair { return "a" }
sub Some::Package::lvalued :lvalue { return "a" }
sub Other::with_prototype($$) { return "a" }
sub ::in_main { return "a" }
sub Old'style { return "a" }
sub plain :method { return "a" }
$x = "a";
