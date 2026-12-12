my $subtotal = subtotal($order);
my %prices = (subtotal => 1, resub => 2);
print subtotal;

sub real_sub {
    return subtotal(@_);
}

my $anonymous = sub { return 1 };
