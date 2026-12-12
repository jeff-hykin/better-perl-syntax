# Heredocs, whose text starts on the line after the marker, while the rest of the marker's line is still code.
print_text( <<"END", 1 );
text with $variable and "quotes"
END
my $after_parentheses = 1;

my %texts = (
    first  => <<'END',
text without $variable
END
    second => <<END . "more", # a comment
text with $variable
END
    third  => 3,
);
print $handle <<END if $texts{first};
  END is only at the start of a line
END
sub usage { return <<'' }
ends at an empty line

my $indented = lc(<<~END);
    text with $variable
    END
my $literal = [ <<\END ];
text without $variable
END
my $output = trim( <<`END` );
ls $directory
END
my $query = $database->prepare( <<"SQL" );
SELECT * FROM users WHERE id = $id
SQL
print_texts( <<"ONE", <<"TWO" );
first text
ONE
second text
TWO

# no heredocs
my $shifted = 1 << SIZE;
my $string = 'a <<"END" in a string'; # and <<"END" in a comment
my $last = $number << 2;

# directly behind a word, or behind a "\ "
show(sprintf<<END, $name);
Dear %s
END
print STDERR<<END;
Dear $name
END
init( \ <<"END" );
Dear $name
END

# directly behind a bracket or an operator
show([<<"END", 1]);
Dear $name
END
show($text||<<END, 1);
Dear $name
END
$name = 1;

# two on one line, which have the color of the last one, and a shift behind one
show(<<"ONE", <<'TWO', 1 << 2);
Dear $name
ONE
Dear $name
TWO
$name = 1;

# a "<<" in a string from q(), qq{} and friends, which starts no heredoc
$code = q($_=<<'';y;a;b;);
$name = 1;
