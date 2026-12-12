# words that are alone in a block are normal code
sub first { shift }
sub nothing { return }
sub foo { bar }
for my $item (@items) { next }
if ($done) { last }
my @values = map { lc } @names;
my $line = do { local $/; <$handle> };
my $start = do { time };
BEGIN { plan }

# behind a sigil they are names of variables, and in a subscript they are strings
my @copy = @{shift};
my $count = $#{names};
my $text = "${name}";
my $value = $hash{shift};
my $other = $hash->{next};
my $glob = $CORE::GLOBAL::{require};
my $code = *foo{CODE};
my ($first) = @hash{time};
my $deep = $list[0]{time}{next};
