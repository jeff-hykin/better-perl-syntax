try { risky(); }
catch ($error) {
    warn $error if $error isa My::Error;
}
finally { cleanup(); }

try
{
    defer { cleanup(); }
}
catch
{
    return;
}

class Point::Colored 1.0 :isa(Point) {
    field $color :param = "red";
    field @history;
    field %seen :reader(seen_map);
    field $size :param :reader //= 1;

    ADJUST { push @history, $color; }

    method paint ($new_color) {
        $color = $new_color;
        return __CLASS__;
    }
    method history;
    my $callback = method { return $color; };
}
class Plain;

print "some" if any { $_ > 1 } @numbers;
print "each" if all { $_ > 1 } @numbers;

# the same names used for other things
my %options = (try => 1, class => 2, field => 3, method => 4, isa => "Foo", any => 5);
print $options{try}, $options{class}, $options{isa};
my ($class, $method, @field) = (class($x), method($x), field($x));
print any(@list), all(@list), try($code), isa($x, "Foo");
$object->try->class->method(1)->isa("Foo");
My::any { 1 };
has size => (is => "ro", isa => "Int");
sub method { 1 }
