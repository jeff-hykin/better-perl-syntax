# the text after __END__ is data, except for the POD in it (overview.pl has an example of __DATA__)
print while <DATA>;

__END__
apples 2
my $pears = 3; # B<not> code, a comment or POD

=head1 Fruit Salad

Serve B<cold>.

=cut

kiwis 4
