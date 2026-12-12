# Shifts by a constant, which look like the start of a heredoc when there is no space behind the "<<".
$flags = 1<<READ | 1<<WRITE; $flags = $x<<READ; $flags = ($x + 1)<<READ; $flags = $bits{x}<<READ;
$flags = 1 << READ; $flags = 1<<2; $flags <<= READ;
$flags = 1 <<READ; $flags = $x <<READ | $Foo::bar <<WRITE;
$flags = ( $x + 1 ) <<READ if $bits[0] <<READ;
print $handle <<END;
a heredoc for $x
END
print STDERR <<END;
another one
END
Foo::show <<END;
and one more
END
$x = 1;
