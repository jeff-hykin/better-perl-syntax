# patterns for file names are strings
my @files = (<*.c *.h>);
my @modules = <lib/*.pm>;
my @in_folder = <$folder/*.{txt,md}>;
my @escaped = (<$folder/my\ files/*>);
my @home = (<~/*>);
unlink <*.tmp>;
for my $file ( sort <$folder/*> ) { print $file }

# reads from a handle are not
my $line = <STDIN>;
my @lines = (<$handle>);
my @rest = (<>);
my @safe = (<<>>);
my $next = <$Some::HANDLE>;

# comparisons are not either
my $between = ( $list[0] <5 and $hash{size} >3 );
my $order = $left <=> $right;
my $smaller = $left <$right;
my $ordered = ( $sort <5 and $size >3 );
