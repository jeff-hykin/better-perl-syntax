require 'json'
require 'yaml'
require 'fileutils'
require 'pathname'

require 'ruby_grammar_builder'
require_relative './tokens.rb'
require_relative './gates.rb'

# 
# 
# Perl grammar
# 
# 
grammar = Grammar.fromTmLanguage("./main/modified.tmLanguage.json")

# 
# Builtin Helpers (part of ruby grammar builder)
# 
    # @space
    # @spaces
    # @digit
    # @digits
    # @standard_character
    # @word
    # @word_boundary
    # @white_space_start_boundary
    # @white_space_end_boundary
    # @start_of_document
    # @end_of_document
    # @start_of_line
    # @end_of_line

#
# Custom Helpers
#
    part_of_a_variable = /[a-zA-Z_][a-zA-Z0-9_]*/
    @standard_character = /[a-zA-Z0-9_]/
    # this is really useful for keywords. eg: variableBounds[/new/] wont match "newThing" or "thingnew"
    variableBounds = ->(regex_pattern) do
        lookBehindToAvoid(@standard_character).then(regex_pattern).lookAheadToAvoid(@standard_character)
    end
    @variable = variableBounds[part_of_a_variable]

# 
# shared patterns
# 
    def numeric_constant(separator:"'")
        # both C and C++ treat any sequence of digits, letter, periods, and valid separators
        # as a single numeric constant even if such a sequence forms no valid
        # constant/literal
        # additionally +- are part of the sequence when immediately succeeding e,E,p, or P.
        # the outer range pattern does not attempt to actually process the numbers
        # stops before "..", because that is the range operator
        valid_single_character = /(?:[0-9a-zA-Z_]|\.(?!\.)|#{separator})/
        valid_after_exponent = lookBehindFor(/[eEpP]/).then(/[+-]/)
        valid_character = Pattern.new(valid_single_character).or(valid_after_exponent)
        end_pattern = /$/
        
        number_separator_pattern = Pattern.new(
            should_partial_match: [ "1#{separator}1" ],
            should_not_partial_match: [ "1#{separator}#{separator}1", "1#{separator}#{separator}" ],
            match: lookBehindFor(/[0-9a-fA-F]/).then(/#{separator}/).lookAheadFor(/[0-9a-fA-F]/),
            tag_as:"punctuation.separator.constant.numeric",
            )

        hex_digits = hex_digits = Pattern.new(
            should_fully_match: [ "1", "123456", "DeAdBeeF", "49#{separator}30#{separator}94", "DeA#{separator}dBe#{separator}eF", "dea234f4930" ],
            should_not_fully_match: [ "#{separator}3902" , "de2300p1000", "0x000" ],
            should_not_partial_match: [ "p", "x", "." ],
            match: Pattern.new(/[0-9a-fA-F]/).zeroOrMoreOf(Pattern.new(/[0-9a-fA-F]/).or(number_separator_pattern)),
            tag_as: "constant.numeric.hexadecimal",
            includes: [ number_separator_pattern ],
            )
        decimal_digits = Pattern.new(
            should_fully_match: [ "1", "123456", "49#{separator}30#{separator}94" , "1#{separator}2" ],
            should_not_fully_match: [ "#{separator}3902" , "1.2", "0x000" ],
            match: Pattern.new(/[0-9]/).zeroOrMoreOf(Pattern.new(/[0-9]/).or(number_separator_pattern)),
            tag_as: "constant.numeric.decimal",
            includes: [ number_separator_pattern ],
            )
        # 0'004'000'000 is valid (i.e. a number separator directly after the prefix)
        octal_digits = Pattern.new(
            should_fully_match: [ "1", "123456", "47#{separator}30#{separator}74" , "1#{separator}2" ],
            should_not_fully_match: [ "#{separator}3902" , "1.2", "0x000" ],
            match: oneOrMoreOf(Pattern.new(/[0-7]/).or(number_separator_pattern)),
            tag_as: "constant.numeric.octal",
            includes: [ number_separator_pattern ],
            )
        binary_digits = Pattern.new(
            should_fully_match: [ "1", "100100", "10#{separator}00#{separator}11" , "1#{separator}0" ],
            should_not_fully_match: [ "#{separator}3902" , "1.2", "0x000" ],
            match: Pattern.new(/[01]/).zeroOrMoreOf(Pattern.new(/[01]/).or(number_separator_pattern)),
            tag_as: "constant.numeric.binary",
            includes: [ number_separator_pattern ],
            )

        hex_prefix = Pattern.new(
            should_fully_match: ["0x", "0X"],
            should_partial_match: ["0x1234"],
            should_not_partial_match: ["0b010x"],
            match: Pattern.new(/\G/).then(/0[xX]/),
            tag_as: "keyword.other.unit.hexadecimal",
            )
        octal_prefix = Pattern.new(
            should_fully_match: ["0", "0o", "0O"],
            should_partial_match: ["01234", "0o1234"],
            match: Pattern.new(/\G/).then(/0[oO]?/),
            tag_as: "keyword.other.unit.octal",
            )
        binary_prefix = Pattern.new(
            should_fully_match: ["0b", "0B"],
            should_partial_match: ["0b1001"],
            should_not_partial_match: ["0x010b"],
            match: Pattern.new(/\G/).then(/0[bB]/),
            tag_as: "keyword.other.unit.binary",
            )
        decimal_prefix = Pattern.new(
            should_partial_match: ["1234"],
            match: Pattern.new(/\G/).lookAheadFor(/[0-9.]/).lookAheadToAvoid(/0[xXbB]/),
            )
        numeric_suffix = Pattern.new(
            should_fully_match: ["u","l","UL","llU"],
            should_not_fully_match: ["lLu","uU","lug"],
            match: Pattern.new(/[uU]/).or(/[uU]ll?/).or(/[uU]LL?/).or(/ll?[uU]?/).or(/LL?[uU]?/).or(/[fF]/).lookAheadToAvoid(/\w/),
            tag_as: "keyword.other.unit.suffix.integer",
            )

        # see https://en.cppreference.com/w/cpp/language/floating_literal
        hex_exponent = Pattern.new(
            should_fully_match: [ "p100", "p-100", "p+100", "P100" ],
            should_not_fully_match: [ "p0x0", "p-+100" ],
            match: lookBehindToAvoid(/#{separator}/).then(
                    match: /[pP]/,
                    tag_as: "keyword.other.unit.exponent.hexadecimal",
                ).maybe(
                    match: /\+/,
                    tag_as: "keyword.operator.plus.exponent.hexadecimal",
                ).maybe(
                    match: /\-/,
                    tag_as: "keyword.operator.minus.exponent.hexadecimal",
                ).then(
                    match: decimal_digits.groupless,
                    tag_as: "constant.numeric.exponent.hexadecimal",
                    includes: [ number_separator_pattern ]
                ),
            )
        decimal_exponent = Pattern.new(
            should_fully_match: [ "e100", "e-100", "e+100", "E100", ],
            should_not_fully_match: [ "e0x0", "e-+100" ],
            match: lookBehindToAvoid(/#{separator}/).then(
                    match: /[eE]/,
                    tag_as: "keyword.other.unit.exponent.decimal",
                ).maybe(
                    match: /\+/,
                    tag_as: "keyword.operator.plus.exponent.decimal",
                ).maybe(
                    match: /\-/,
                    tag_as: "keyword.operator.minus.exponent.decimal",
                ).then(
                    match: decimal_digits.groupless,
                    tag_as: "constant.numeric.exponent.decimal",
                    includes: [ number_separator_pattern ]
                ),
            )
        hex_point = Pattern.new(
            # lookBehind/Ahead because there needs to be a hex digit on at least one side
            match: lookBehindFor(/[0-9a-fA-F]/).then(/\./).or(Pattern.new(/\./).lookAheadFor(/[0-9a-fA-F]/)),
            tag_as: "constant.numeric.hexadecimal",
            )
        decimal_point = Pattern.new(
            # lookBehind/Ahead because there needs to be a decimal digit on at least one side
            match: lookBehindFor(/[0-9]/).then(/\./).or(Pattern.new(/\./).lookAheadFor(/[0-9]/)),
            tag_as: "constant.numeric.decimal.point",
            )
        floating_suffix = Pattern.new(
            should_fully_match: ["f","l","L","F"],
            should_not_fully_match: ["lLu","uU","lug","fan"],
            match: Pattern.new(/[lLfF]/).lookAheadToAvoid(/\w/),
            tag_as: "keyword.other.unit.suffix.floating-point"
            )

        #
        # How this works
        # 
        # first a range (the whole number) is found
        # then, after the range is found, it starts to figure out what kind of number/constant it is
        # it does this by matching one of the includes
        return Pattern.new(
            # starts with a lookahead for the first character, because Oniguruma can't skip ahead to it by itself behind a lookbehind
            # names the ASCII digits there instead of "\d", because Oniguruma only skips ahead to ASCII characters, and Perl's numbers
            # have no other digits
            match: lookAheadFor(/[.0-9]/).lookBehindToAvoid(/\w/).then(/(?:(?<!\.)\.)?\d/).zeroOrMoreOf(valid_character),
            includes: [
                PatternRange.new(
                    start_pattern: lookAheadFor(/./),
                    end_pattern: end_pattern,
                    # only a single include pattern should match
                    includes: [
                        # floating point
                        hex_prefix    .maybe(hex_digits    ).then(hex_point    ).maybe(hex_digits    ).maybe(hex_exponent    ).maybe(floating_suffix).then(end_pattern),
                        decimal_prefix.maybe(decimal_digits).then(decimal_point).maybe(decimal_digits).maybe(decimal_exponent).maybe(floating_suffix).then(end_pattern),
                        # numeric
                        binary_prefix .then(binary_digits )                        .maybe(numeric_suffix).then(end_pattern),
                        octal_prefix  .then(octal_digits  )                        .maybe(numeric_suffix).then(end_pattern),
                        hex_prefix    .then(hex_digits    ).maybe(hex_exponent    ).maybe(numeric_suffix).then(end_pattern),
                        decimal_prefix.then(decimal_digits).maybe(decimal_exponent).maybe(numeric_suffix).then(end_pattern),
                        # invalid
                        Pattern.new(
                            match: oneOrMoreOf(Pattern.new(valid_single_character).or(valid_after_exponent)),
                            tag_as: "invalid.illegal.constant.numeric"
                        )
                    ]
                )
            ]
        )
    end
    
    def bracketed(opening, closing, scope, includes = [:$initial_context], **options)
        PatternRange.new(
            **options,
            start_pattern: Pattern.new(match: opening, tag_as: scope),
            end_pattern: Pattern.new(match: closing, tag_as: scope),
            includes: includes,
        )
    end

    # only matches at the start of a statement, because an "if" behind one, like in "{ return if $done }", has no block, and would take the "}" around it as its end
    def c_style_control(keyword, followed_by: /(?=\(|$)/)
        PatternRange.new(
            start_pattern: Pattern.new(/(?:^|(?<=[{};:]))\s*+/).then(
                match: lookBehindToAvoid(@standard_character).then(/#{keyword}/).lookAheadToAvoid(@standard_character),
                tag_as: "keyword.control.#{keyword}"
            ).then(/\s*+/).then(followed_by),
            # ends behind its block, or in front of a "}" when it has none, because then it is a statement modifier on a line of its own, like
            # in "return 0\n if ($done)\n }", and the "}" closes the block around it
            end_pattern: Pattern.new(
                match: Pattern.new(
                    match: /;/,
                    tag_as: "punctuation.terminator.statement"
                ).or(lookBehindFor(/\}/)).or(lookAheadFor(/\}/))
            ),
            includes: [
                # has to come before the body, which would otherwise start at the second subscript when a line starts with "if ($done) or $hash{a}{b}"
                :hash_subscript,
                # the ".perl" in these scopes is a workaround for a bug in ruby_grammar_builder
                bracketed(/\(/, /\)/, "punctuation.section.parens.control", tag_content_as: "meta.control.evaluation.perl"),
                bracketed(/\{/, /\}/, "punctuation.section.block.control", tag_content_as: "meta.control.body.perl"),
                :$initial_context,
            ]
        )
    end

    
# 
# utils
# 
    # NOTE: this pattern can match 0-spaces so long as its still a word boundary
    # std_space = Pattern.new(
    #     Pattern.new(
    #         at_least: 1,
    #         quantity_preference: :as_few_as_possible,
    #         match: Pattern.new(
    #                 match: @spaces,
    #                 dont_back_track?: true
    #             )
    #     # zero length match
    #     ).or(
    #         Pattern.new(/\b/).or(
    #             lookBehindFor(/\W/)
    #         ).or(
    #             lookAheadFor(/\W/)
    #         ).or(
    #             @start_of_document
    #         ).or(
    #             @end_of_document
    #         )
    #     )
    # )
    # equivlent to above, but with less generated wrappers (more optimized)
    std_space = /(?>\s+)+?|\b|(?<=\W)|(?=\W)|\A|\Z/
#
#
# Contexts
#
#
    # The order of the rules only decides which one wins where two of them match at the same place. Rules that can't, like keywords
    # that are different words, can stand in any order, and the gates below use that to group rules by what they start with. So before
    # moving a rule into another gate, check that it can't match at the same place as any rule it passes on the way.
    #
    # no word is running here, so one can start
    word_start = "(?<![a-zA-Z0-9_])"
    # the start of a line, or of a statement behind another one
    statement_start = "(?:^|(?<=[{};:]))"
    # in front of the quote-like operators: not a method, a part of a package name, or a variable
    quote_like = "\\b(?<!->|::|[$@%&])"
    grammar[:$initial_context] = [
            :hash_subscript,
            # has to come before the rest, because a method can have the name of any keyword, builtin or quote-like operator
            :method_call,
            # the keywords that are one match, which the tokenizer takes in one step
            gate("",
                # has to come before everything that matches words, because "=>" also quotes keywords, builtins and quote-like operators
                # can stand behind the subscripts and methods above, which start with other characters
                # shares the regex of this gate, because both can start at any character, and the WebAssembly tokenizer tries each such
                # regex at every character of a line
                :word_before_fat_comma,
                gate("(?=[acdfilmost])#{word_start}", :newer_keywords, :storage_declares),
                gate("^(?=\\s*+[abcehorsw])", :moose_keywords),
            ),
            # the keywords that start a range
            gate("",
                gate("(?=[cfmrsu])#{word_start}", :newer_keyword_statements, :using_statement, :function_definition),
                gate("#{statement_start}(?=\\s*+[efiw])", :control_flow),
                # has to come after "sub" and "my", which can't be labels
                gate("^(?=\\s*+[a-zA-Z_][a-zA-Z0-9_]*+\\s*+:)", :label),
            ),
            :numbers,
            :inline_regex,
            :multiline_regex,
            :special_identifiers,
            :keyword_operators,
            :line_comment,
            :block_comment,
            # has to come before the variables, because it looks at the one in front of the "%"
            :modulus,
            gate("(?=[$@%*&])",
                :variable,
                # not part of :variable, because strings and regexes include that, and hashes don't interpolate
                :hash_variable,
                :typeglob,
                :ampersand_name,
            ),
            :old_package_separator,
            :stat_filehandle,

            # all the originals from "modified.tmLanguage.json"
            gate("(?=[mqsty])#{quote_like}", :match_operator, :substitution, :transliteration),
            # the ones that are one match
            gate("",
                # has to come before the keywords, because the braces of ${ name } quote them
                gate("(?<=\\{)", :anon_pattern_8),
                gate("^(?=\\s*+[ABCDEIU])", :anon_pattern_11),
                gate("(?=-)", :anon_pattern_18),
                gate("(?=[_a-z])#{word_start}", :anon_pattern_10, :anon_pattern_14, :anon_pattern_16, :anon_pattern_17, :anon_pattern_19, :operator_alone),
                gate("(?=[<=\\-])", :anon_pattern_20),
            ),
            # the leading tabs, outside of a gate, because most lines start with them
            :anon_pattern_12,
            gate("(?=[_p])#{word_start}", :anon_pattern_9, :anon_pattern_15),
            gate("(?=<)", :heredoc_marker),
            # looks for any "<<" on the line once for all heredocs, because that reads the whole line
            gate("(?=\\n\\Z(?<=<<.*\\n))", :heredoc_text),
            # has to come after the heredocs, because their text also starts at the end of a line
            # outside of the gate below, because it starts at the end of every fourth line, and a gate takes the tokenizer two more steps
            :regex_on_next_line,
            gate("(?=\\n)(?<=[\\w)\\]\\s])",
                :quote_like_on_next_line,
                # has to come after the others, because their lines can end with a word, too
                :division_on_next_line,
            ),
            # only for the heredocs that :heredoc_marker leaves out
            gate("(?=<)", *(21..42).map { |number| :"anon_pattern_#{number}" }),
            # the quotes, outside of a gate, because they are frequent, and a gate takes the tokenizer two more steps
            :anon_pattern_46,
            :anon_pattern_48,
            :anon_pattern_49,
            # the quote-like operators q, qq, qw and qx
            gate("(?=q)", *[43, 44, 45, 47, *50..61].map { |number| :"anon_pattern_#{number}" }),
            :anon_pattern_62,
            :anon_pattern_63,
            :anon_pattern_65,
            :repetition,
            # has to come after the keywords and builtins above, because it matches any word before a "("
            :function_call,
            :anon_pattern_66,
            :anon_pattern_67,
            
            :operators,
            :punctuation,
        ]
#
#
# Patterns
#
#
    # 
    # comment
    #
    # ends codes like B<a I<b> c> behind their own bracket, and codes like C<< $x->y >> at as many brackets as they start with
    nested_code = "(?<code>[A-Z](?:<<\\s.*?\\s>>|<<<\\s.*?\\s>>>|<<<<\\s.*?\\s>>>>|<(?!<+\\s)(?>(?:\\g<code>|[^>])*)>))"
    pod_code = ->(letters, text_scope) do
        text = { patterns: [{ include: "#pod-formatting" }] }
        text[:name] = text_scope if text_scope
        ["<(?!<+\\s)(?<text>(?>(?:#{nested_code}|[^>])+))>", "<<(\\s.*?\\s)>>", "<<<(\\s.*?\\s)>>>", "<<<<(\\s.*?\\s)>>>>"].map do |text_in_brackets|
            { match: "#{letters}#{text_in_brackets}", name: "entity.name.type.instance.pod.perl", captures: { "1" => text } }
        end
    end
    grammar[:"pod-formatting"] = {
        patterns: [
            *pod_code["I", "markup.italic.pod.perl"],
            *pod_code["B", "markup.bold.pod.perl"],
            *pod_code["C", "markup.raw.pod.perl"],
            *pod_code["L", "markup.underline.link.hyperlink.pod.perl"],
            *pod_code["[EFSX]", nil],
            { match: "Z<>", name: "entity.name.type.instance.pod.perl" },
        ]
    }
    grammar[:block_comment] = PatternRange.new(
        tag_as: "comment.block.documentation.perl",
        start_pattern: Pattern.new(
            # starts with a lookahead for the first character, for the same reason as the version numbers
            match: /(?==)^(?==[a-zA-Z]+)/,
        ),
        end_pattern: Pattern.new(
            match: /^(?:=cut\b.*$)/,
            includes: [
                :pod,
            ]
        ),
        includes: [
            :pod,
        ],
    )
    #
    # heredocs
    #
        # starts the text at the end of the line and finds its marker by looking back, because a range that starts at the marker would hide
        # the rest of the line, like the ")" in f(<<"END", 1), from the ranges around it
        # only does so when the quotes on the line are balanced, because the marker could otherwise be in a string or a comment
        quotes_balanced = /(?:\$#|[^"'#\\\n]|\\.|"(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)*')*/.source
        # takes a "<<" directly behind a lowercase word for a heredoc, as in print<<END, because constants in front of a shift are uppercase
        # leaves out a "<<" with a space between it and a number, a variable or a closing bracket, because that is a shift, like "$x <<READ",
        # except for the variable in "print $handle <<END"
        before_space = "(?:^|[^\\w\\s)\\]\"'#]|(?:^|[^\\w$@%:])(?:\\w+::)*[a-zA-Z_]\\w*|\\b(?:printf?|say)\\s+\\$[\\w:]+)"
        before_marker = "^(?:[a-z_]\\w*|#{quotes_balanced}(?:[(\\[.,=>{?:;&|!\\\\]|#{before_space}\\s+|[\\s(.,={?;][a-z_]\\w*|\\b(?:printf?|say)\\s+[A-Z]\\w*))?"
        after_marker = "(?:[\\s;,.)}\\]:?-]#{quotes_balanced})?(?:#.*)?\\n"
        heredoc_marker = ->(label, name) do
            {
                match: "((<<)(?<=#{before_marker}<<)#{label})(?=#{after_marker})",
                captures: {
                    "1" => { name: "punctuation.definition.string.perl #{name}" },
                    "2" => { name: "punctuation.definition.heredoc.perl" },
                },
            }
        end
        grammar[:heredoc_marker] = {
            patterns: [
                # allows no "$" in the labels, because that is mostly a marker in a string that contains code, like qq{<<'$name';\n}
                heredoc_marker['~?\s*"[^"$\n]*"', "string.unquoted.heredoc.doublequote.perl"],
                heredoc_marker["~?\\s*'[^'$\\n]*'", "string.unquoted.heredoc.quote.perl"],
                heredoc_marker['~?\\\\[a-zA-Z_]\w*', "string.unquoted.heredoc.quote.perl"],
                heredoc_marker['~?\s*`[^`\n]*`', "string.unquoted.heredoc.backtick.perl"],
                heredoc_marker['~?[a-zA-Z_]\w*', "string.unquoted.heredoc.perl"],
            ]
        }
        interpolated = [{ include: "#escaped_char" }, { include: "#variable" }]
        # takes the text of all heredocs on a line as that of the last one, because a range can only end at one label, and its patterns can't
        # refer to the labels of its start
        # leaves out "<<" that can only be a shift, and spells "a < that isn't the first of a <<" out, because lookaheads have no effect in a
        # lookbehind
        no_marker_behind = /(?:\$#|[^"'#\\\n<]|\\.|<[^<"'#\\\n]|<<(?:=|\s*[\d$])|"(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)*')*/.source
        after_last_marker = "(?:[\\s;,.)}\\]:?-]#{no_marker_behind})?(?:#.*)?\\n"
        # the "\n" that vscode-textmate puts at the end of every line, followed by the end of the string, because Oniguruma would otherwise read
        # the whole line to find it
        # uses \Z, because vscode-textmate turns \z into "$(?!\n)(?<!\n)", which never matches behind a "\n"
        line_end = "\\n\\Z"
        # a q(), qq{}, qw[] or qx() that is still open, because a "<<" in it, like in q($_=<<'';y;...), is part of the string
        in_q_string = "(?:^|[^\\w$@%&>:])q[qwx]?\\s*(?:\\((?:[^()\\\\\\n]|\\\\.)*|\\{(?:[^{}\\\\\\n]|\\\\.)*|\\[(?:[^\\[\\]\\\\\\n]|\\\\.)*)"
        heredoc_text = ->(label, name, patterns) do
            {
                # looks for any "<<" first, because the whole check is slow and would otherwise run at the end of every line
                begin: "#{line_end}(?<=<<.*\\n)(?<!#{in_q_string}<<.*\\n)(?<=#{before_marker}<<(~?)(?:#{label})#{after_last_marker})",
                # only allows spaces before the label when the first group is "~", because "(?!)" never matches
                end: "^(?:(?!\\1)\\s*)?\\2\\3\\4$",
                endCaptures: { "0" => { name: "punctuation.definition.string.perl string.unquoted.heredoc.perl" } },
                contentName: name,
                patterns: patterns,
            }
        end
        embedded_languages = {
            "HTML"       => ["text.html.embedded.perl"        , "text.html.basic"  ],
            "XML"        => ["text.xml.embedded.perl"         , "text.xml"         ],
            "CSS"        => ["text.css.embedded.perl"         , "source.css"       ],
            "JAVASCRIPT" => ["text.js.embedded.perl"          , "source.js"        ],
            "SQL"        => ["source.sql.embedded.perl"       , "source.sql"       ],
            "POSTSCRIPT" => ["source.postscript.embedded.perl", "source.postscript"],
        }
        grammar[:heredoc_text] = {
            patterns: [
                *embedded_languages.flat_map do |label, (name, language)|
                    [
                        heredoc_text["\\s*\"(#{label})\"|(#{label})", name, [*interpolated, { include: language }]],
                        heredoc_text["\\s*'(#{label})'", name, [{ include: language }]],
                    ]
                end,
                heredoc_text['\s*"([^"$\n]*)"|\s*`([^`\n]*)`|([a-zA-Z_]\w*)', "string.unquoted.heredoc.perl", interpolated],
                heredoc_text["\\s*'([^'$\\n]*)'|\\\\([a-zA-Z_]\\w*)", "string.unquoted.heredoc.quote.perl", []],
            ]
        }
    #
    # numbers
    #
        grammar[:numbers] = [
            # takes a "-" right before a number for its sign where a value is expected, as in "[-1]", "=> -1" or "return -1", but not behind a
            # value, as in "$x -1" or "foo()-1"
            # takes a word followed by a space for a function that "-1" is the argument of, because Perl reads "return -1" or "sleep -1"
            # that way, while a value behind a word without a space, as in "MAX-1", is mostly a subtraction
            { patterns: [{
                match: "(?=-\\.?\\d)(?:(?<=^\\s{0,200})|(?<=[(\\[{,;=<>?:!~&|*/%.^\\\\]\\s{0,20})|(?<=(?:^|[^+])\\+\\s{0,20})|(?<=(?:^|[^-])-\\s{0,20})|(?<=(?:^|[^\\w$@%&*>:#'-])[A-Za-z_]\\w{0,50}\\s{1,20}))-",
                name: "constant.numeric.sign.perl",
            }] },
            # starts with a lookahead for the first character, because Oniguruma can't skip ahead to it by itself behind a lookbehind
            Pattern.new(
                match: /(?=[v0-9])(?<![\w$@%&>:.])(?:v\d+(?:\.\d[\d_]*)+|\d+(?:\.\d[\d_]*){2,})(?![\w.])/,
                tag_as: "constant.numeric.version",
            ),
            numeric_constant(separator:"_"),
        ]
    # 
    # regex
    # 
        # takes " #" for a comment in all regexes that don't end on their line, because these nearly always have an /x, which only stands at
        # their end
        # leaves out the delimiters of the regex, because Perl also looks for its end inside of comments
        comment_without = ->(delimiters) { { match: "(?<=^|\\s)(#)[^#{delimiters}]*", name: "comment.line.number-sign.perl", captures: { "1" => { name: "punctuation.definition.comment.perl" } } } }
        # only matches where Perl expects a value, because a "/" behind one is a division
        # takes an empty regex only where it is common, because "//" is mostly the operator
        # takes a "/ " at the start of a line for a division that goes on from the line before
        # checks for the "/" before the lookbehinds, and limits how far back they look, because Oniguruma tries a lookbehind of unlimited length
        # back to the start of the line wherever it fails, which makes lines with many slashes slow
        spaces_behind = "\\s{0,200}"
        # one of the words, but not as the end of a longer name, a variable, a method or a package
        word_from = ->(words) { "(?:^|[^\\w$@%&*>:-])(?:#{words.join("|")})" }
        regex_function = word_from[%w[split grep if unless while until and or not return when]]
        # the builtins that take no arguments, so that Perl reads a "/", "*" or "&" behind them as an operator
        no_argument_builtin = word_from[%w[
            time times wait wantarray fork getppid getlogin getpwent getgrent gethostent getnetent getprotoent getservent setpwent setgrent
            endpwent endgrent endhostent endnetent endprotoent endservent __FILE__ __LINE__ __PACKAGE__ __SUB__
        ]]
        # a lowercase word and a space, which is mostly a function that takes arguments
        function_behind = "(?:^|[^\\w$@%&*>:#])[a-z_]\\w{0,100}\\s"
        # leaves out the builtins without arguments, and "++" and "--", because a slash behind them is nearly always behind a variable
        regex_expected = "(?<!(?:\\+\\+|--|#{no_argument_builtin})#{spaces_behind})(?<=(?:^|[^\\w\\s)\\]}\"'`$@.>]|=>|\\.\\.|#{function_behind}|#{regex_function})#{spaces_behind})(?!(?<=^#{spaces_behind})/\\s)"
        empty_regex_expected = "(?<=(?:[~(,]|(?:^|\\W)split)#{spaces_behind})"
        slash = { name: "string.regexp.perl punctuation.definition.string.perl" }
        # puts the modifiers into the scope of the regex, because they are part of it
        plain_modifiers = { name: "string.regexp.perl keyword.control.regexp-option.perl" }
        regexp = { include: "#regexp" }
        # puts a rule into a list of patterns, because the builder escapes the regex of a "match" rule without a name
        in_patterns = ->(rule) { { patterns: [rule] } }
        grammar[:inline_regex] = in_patterns[
            match: "(?=/)(?:#{regex_expected}(?!//)|#{empty_regex_expected})(/)((?>[^/\\\\]|\\\\.)*)(/)([a-z]*)",
            captures: { "1" => slash, "2" => { name: "string.regexp.perl", patterns: [regexp] }, "3" => slash, "4" => plain_modifiers },
        ]
        # only starts where no division can stand, or with a "/" alone on its line, because it would otherwise run on through the file
        # leaves out "=", "(", "{", ",", "&" and "|" behind a "$", because $&, $| and friends are variables
        no_division_expected = "(?:[=!]~|(?:^|[^$])[=({,&|]|#{regex_function})#{spaces_behind}"
        multiline_regex = ->(start) do
            {
                begin: start,
                end: "(/)([a-z]*)",
                beginCaptures: { "0" => slash },
                endCaptures: { "1" => slash, "2" => plain_modifiers },
                contentName: "string.regexp.perl",
                patterns: [comment_without["/"], regexp],
            }
        end
        grammar[:multiline_regex] = multiline_regex["(?=/)(?:(?<=#{no_division_expected})/(?!/)|(?<=^#{spaces_behind})/(?=\\s*$))"]
        # goes from the end of a line into the next one, because a rule can't look back at the line before, and a "/" at the start of a line
        # is only surely a regex when that line ends with something like "=~"
        # ends right at the start of the next line when no "/" follows there, and otherwise directly behind the regex
        # checks the last character of the line first, because this runs at the end of every line, and the full lookbehind reads the whole line
        grammar[:regex_on_next_line] = {
            begin: "#{line_end}(?<=[~=({,&|a-z\\s]\\n)(?<=^[^#]*#{no_division_expected}\\n)",
            end: "^(?!\\s*/)|(?<=\\S)",
            patterns: [{ include: "#inline_regex" }, multiline_regex["/(?!/)"]],
        }
        # the same for a "/" alone on its line behind a line that ends with a value, which is a division
        # leaves out lines that start with "=", because those are POD
        grammar[:division_on_next_line] = {
            begin: "#{line_end}(?<=[\\w)\\]]\\n)(?<=^(?:[^#=][^#]*)?[\\w)\\]]\\n)",
            end: "^(?!\\s*/\\s*$)|(?<=\\S)",
            patterns: [{ match: "/", name: "keyword.operator.arithmetic.perl" }],
        }
        # the contents of regexes
        # matches each piece by itself instead of having ranges for groups and classes, because a bracket without a partner, like in a
        # comment, would otherwise hide the end of the regex
        regexp_group_start = "\\((?:\\?(?:<?[=!]|[:|>]|(?:P?<|')\\w+[>']|\\^?[a-z]*(?:-[a-z]+)?:|\\?{0,1}(?=\\{)|[+-]?\\d+|&\\w+|R)|\\*\\w+)?"
        # sets modifiers, like (?i), and would otherwise start a group
        regexp_modifiers = "\\(\\?\\^?[a-z]*(?:-[a-z]+)?\\)"
        posix_class = "\\[[:=.]\\^?\\w+[:=.]\\]"
        regexp_escapes = [
            { match: "\\\\(?:0[0-7]{0,2}|[1-3][0-7]{2}|x(?:\\{[^}]*\\}|\\h{0,2})|o\\{[^}]*\\}|N\\{[^}]*\\})", name: "constant.character.numeric.regexp" },
            { match: "\\\\c.", name: "constant.character.control.regexp" },
            { match: "\\\\(?:[wWsSdDhHvVRNX]|[pP](?:\\{[^}]*\\}|\\w))", name: "constant.character.character-class.regexp" },
            { match: "\\\\.", name: "constant.character.escape.backslash.regexp" },
        ]
        regexp_patterns = ->(variables) do
            one_character = "(\\\\(?:x\\{[^}]*\\}|x\\h\\h|[0-7]{3}|c.|[^wWsSdDhHvVRNXpP])|[^\\]\\\\\\[])"
            class_patterns = [
                { match: posix_class, name: "constant.character.character-class.regexp" },
                {
                    match: "#{one_character}-#{one_character}",
                    name: "constant.other.character-class.range.regexp",
                    captures: { "1" => { patterns: regexp_escapes }, "2" => { patterns: regexp_escapes } },
                },
                # keeps a "$" without a name behind it from the variables, because [$@%] means these characters
                { match: "\\$(?!\\$*(?:[a-zA-Z_{]|::\\w))" },
                *variables,
                *regexp_escapes,
            ]
            no_name_behind = "(?!\\$*(?:[\\w{]|::\\w)|\\^[A-Z])" if variables.any?
            [
                # takes a "$" for the end of the line unless a name follows, because variables like $) and $| are far rarer in a regex
                { match: "\\\\[bBAzZG](?:\\{\\w+\\})?|\\^|\\$#{no_name_behind}", name: "keyword.control.anchor.regexp" },
                *variables,
                { match: "\\\\(?:g(?:\\{[-\\w]+\\}|-?\\d+)|k(?:\\{\\w+\\}|<\\w+>|'\\w+')|(?![1-3][0-7]{2})[1-9]\\d*)", name: "keyword.other.back-reference.regexp" },
                *regexp_escapes,
                { match: "\\.", name: "constant.character.character-class.regexp" },
                { match: "(?:[?+*]|\\{\\s*(?:\\d+\\s*(?:,\\s*\\d*)?|,\\s*\\d+)\\s*\\})[?+]?", name: "keyword.operator.quantifier.regexp" },
                { match: "\\|", name: "keyword.operator.or.regexp" },
                { match: "#{regexp_modifiers}|#{regexp_group_start}|\\)", name: "punctuation.definition.group.regexp" },
                {
                    match: "(\\[)(\\^)?(\\]?(?:#{posix_class}|\\\\.|[^\\]\\\\])*)(\\])",
                    name: "constant.other.character-class.set.regexp",
                    captures: {
                        "1" => { name: "punctuation.definition.character-class.regexp" },
                        "2" => { name: "keyword.operator.negation.regexp" },
                        "3" => { patterns: class_patterns },
                        "4" => { name: "punctuation.definition.character-class.regexp" },
                    },
                },
            ]
        end
        grammar[:regexp] = { patterns: regexp_patterns[[{ include: "#variable" }]] }
        grammar[:regexp_without_variables] = { patterns: regexp_patterns[[]] }
        # Perl counts the brackets inside of a regex in the same kind of brackets
        brackets = { "braces" => ["\\{", "\\}"], "brackets" => ["\\[", "\\]"], "ltgt" => ["<", ">"], "parens" => ["\\(", "\\)"] }
        ["braces", "brackets", "ltgt"].each do |kind|
            opening, closing = brackets[kind]
            grammar[:"nested_#{kind}_regexp"] = { patterns: [{ begin: opening, end: closing, patterns: [comment_without[opening + closing], regexp, { include: "#nested_#{kind}_regexp" }] }] }
        end
        group_bracket = { "0" => { name: "punctuation.definition.group.regexp" } }
        grammar[:nested_parens_regexp] = {
            patterns: [
                { match: regexp_modifiers, name: "punctuation.definition.group.regexp" },
                { begin: regexp_group_start, end: "\\)", beginCaptures: group_bracket, endCaptures: group_bracket, patterns: [comment_without["()"], { include: "#nested_parens_regexp" }, regexp] },
            ]
        }
        regexp_in = ->(kind) do
            comment, nested = comment_without[brackets[kind].join], { include: "#nested_#{kind}_regexp" }
            # groups have to come first in parens, because #regexp matches their brackets one by one, but last elsewhere, because #regexp has
            # rules for things like {2,3} and [a-z]
            kind == "parens" ? [comment, nested, regexp] : [comment, regexp, nested]
        end
    #
    # m, qr, s and tr
    #
        # only allows spaces in front of the common delimiters, because things like "m - 1" are code
        delimiter = "(?:\\s+(?=[/!|'\"]))?([^\\s\\w()\\[\\]{}<>])"
        # the text up to the delimiter in the given group, which doesn't count behind a backslash
        up_to = ->(group) { "(?>(?!\\#{group})[^\\\\]|\\\\.)*" }
        up_to_delimiter = "(#{up_to[2]})(\\2)"
        # only allows the common delimiters in a regex with several lines, and others only behind a =~ or at the start of a line, because it
        # would otherwise run on through the file
        # has several groups, because most comments have no "/" in them, but many a "!" or "%"
        multiline_delimiters = { "/" => "\\s*(/)", "!|#%~@" => "\\s*([!|#%~@])", ",:;" => "(?=[,:;])(?<=(?:[=!]~|^)#{spaces_behind}\\w{1,2})([,:;])" }
        multiline_delimiter = "(?:\\s*(?=[/!|#%~@])|(?=[,:;])(?<=(?:[=!]~|^)#{spaces_behind}\\w{1,2}))(.)"
        quote = { name: "punctuation.definition.string.perl" }
        operator = { name: "punctuation.definition.string.perl support.function.perl" }
        modifiers = { name: "punctuation.definition.string.perl keyword.control.regexp-option.perl" }
        operator_captures = { "1" => operator, "2" => quote }
        closing_delimiter = "(\\2)([a-z]*)"
        closing_captures = { "1" => quote, "2" => modifiers }
        # a name of nil is for a bracket at the start of the line after the operator, see :quote_like_on_next_line
        operator_before = ->(name) { name ? "#{quote_like}(#{name})" : "\\G()" }
        regex_in_brackets = ->(name, scope) do
            brackets.map do |kind, (opening, closing)|
                {
                    begin: "#{operator_before[name]}\\s*(#{opening})",
                    end: "(#{closing})([a-z]*)",
                    name: "#{scope}.nested_#{kind}.perl",
                    beginCaptures: operator_captures,
                    endCaptures: closing_captures,
                    patterns: regexp_in[kind],
                }
            end
        end
        regex_operators = { "m" => "string.regexp.find-m", "qr" => "string.regexp.compile" }
        grammar[:match_operator] = {
            patterns: regex_operators.flat_map do |name, scope|
                [
                    {
                        match: "#{quote_like}(#{name})\\s*(')#{up_to_delimiter}([a-z]*)",
                        name: "#{scope}.single-quote.perl",
                        captures: { "1" => operator, "2" => quote, "3" => { patterns: [{ include: "#regexp_without_variables" }] }, "4" => quote, "5" => modifiers },
                    },
                    {
                        match: "#{quote_like}(#{name})#{delimiter}#{up_to_delimiter}([a-z]*)",
                        name: "#{scope}.simple-delimiter.perl",
                        captures: { "1" => operator, "2" => quote, "3" => { patterns: [regexp] }, "4" => quote, "5" => modifiers },
                    },
                    *multiline_delimiters.map do |delimiters, start|
                        {
                            begin: "#{quote_like}(#{name})#{start}",
                            end: closing_delimiter,
                            name: "#{scope}.simple-delimiter.perl",
                            beginCaptures: operator_captures,
                            endCaptures: closing_captures,
                            patterns: [comment_without[delimiters], regexp],
                        }
                    end,
                    *regex_in_brackets[name, scope],
                ]
            end
        }
        replacement_in = ->(kind) { kind == "simple" ? interpolated : [*interpolated, { include: "#nested_#{kind}_interpolated" }] }
        # the delimiter of a second part behind brackets, like in s{a}/b/
        second_delimiter = "([^\\s\\w\\[\\](){}<>,;])"
        # has two brackets or delimiters, which can stand on different lines, so it has a range around both
        in_two_brackets = ->(name, scope, first, second, *more_seconds) do
            {
                begin: name ? "#{quote_like}(?=(?:#{name})\\s*[\\[({<])" : "\\G(?=\\s*[\\[({<])",
                end: "([a-z]*)(?=\\s+\\S|\\s*[^\\w\\s]|(?<!\\n)\\s*$)",
                applyEndPatternLast: 1,
                endCaptures: { "1" => { name: "#{scope}.perl punctuation.definition.string.perl keyword.control.regexp-option.perl" } },
                patterns: [
                    *brackets.map do |kind, (opening, closing)|
                        { begin: "#{name ? "(#{name})" : "\\G()"}\\s*(#{opening})", end: closing, name: "#{scope}.nested_#{kind}.perl", beginCaptures: operator_captures, endCaptures: { "0" => quote }, patterns: first[kind] }
                    end,
                    *more_seconds,
                    *brackets.map do |kind, (opening, closing)|
                        { begin: opening, end: closing, name: "#{scope}.format.nested_#{kind}.perl", captures: { "0" => quote }, patterns: second[kind] }
                    end,
                    { begin: "'", end: "'", name: "#{scope}.format.single_quote.perl", captures: { "0" => quote }, patterns: [{ match: "\\\\['\\\\]", name: "constant.character.escape.perl" }] },
                    { match: "(?<=^|\\s)#.*", name: "comment.line.number-sign.perl" },
                    { begin: second_delimiter, end: "\\1", name: "#{scope}.format.simple_delimiter.perl", captures: { "0" => quote }, patterns: second["simple"] },
                    # only takes spaces in front of the second part, because behind it, like in s{a}{b} if $x, they would keep the range from ending
                    { match: "\\s++(?![^\\[({<'\"/#])" },
                ],
            }
        end
        substitution = "string.regexp.replace"
        # the second part of s///e, with a scope that lets themes give it the color of code instead of that of a string
        code = { name: "meta.embedded.expression.perl", patterns: [{ include: "$self" }] }
        in_substitution = ->(scopes) { { name: "#{substitution}.perl #{scopes[:name]}" } }
        code_in_brackets = brackets.values.map do |opening, closing|
            closed = "(?<closed>#{opening}(?:[^#{opening}#{closing}\\\\]++|\\\\.|\\g<closed>)*+#{closing})"
            {
                # takes brackets that don't close on their line for code as well, because they nearly always are
                begin: "(?!#{closed}(?![a-z]*e))#{opening}",
                end: closing,
                contentName: code[:name],
                captures: { "0" => in_substitution[quote] },
                patterns: code[:patterns],
            }
        end
        # is for a second part with other delimiters than the first, like in s{a}/code/e
        code_behind_bracket = {
            match: "#{second_delimiter}(#{up_to[1]})(\\1)(?=[a-z]*e)",
            captures: { "1" => in_substitution[quote], "2" => code, "3" => in_substitution[quote] },
        }
        # a name of nil is for a delimiter at the start of the line after the operator, which can't be a "#", because that starts a comment
        two_parts = ->(names) do
            start = names ? "#{quote_like}(#{names})#{delimiter}" : "\\G()\\s*([^\\s\\w()\\[\\]{}<>#])"
            "#{start}#{up_to_delimiter}#{up_to_delimiter}"
        end
        first_part = { name: "#{substitution}.simple_delimiter.perl", patterns: [regexp] }
        substitution_in_brackets = ->(name) { in_two_brackets[name, substitution, regexp_in, replacement_in, *code_in_brackets, code_behind_bracket] }
        # the substitutions with a simple delimiter that end on their line, with code or text in the second part
        substitution_on_one_line = ->(name) do
            [
                {
                    match: "#{two_parts[name]}([a-z]*e[a-z]*)",
                    captures: {
                        "1" => in_substitution[operator],
                        "2" => in_substitution[quote],
                        "3" => first_part,
                        "4" => in_substitution[quote],
                        "5" => code,
                        "6" => in_substitution[quote],
                        "7" => in_substitution[modifiers],
                    },
                },
                {
                    match: "#{two_parts[name]}([a-z]*)",
                    name: "#{substitution}.simple_delimiter.perl",
                    captures: {
                        "1" => operator,
                        "2" => quote,
                        "3" => { patterns: [regexp] },
                        "4" => quote,
                        "5" => { name: "#{substitution}.format.simple_delimiter.perl", patterns: interpolated },
                        "6" => quote,
                        "7" => modifiers,
                    },
                },
            ]
        end
        grammar[:substitution] = {
            patterns: [
                *substitution_on_one_line["s"],
                # takes a second part with several lines for code, because it nearly always is, and the modifiers only come at its end
                {
                    begin: "#{quote_like}(s)#{multiline_delimiter}#{up_to_delimiter}",
                    end: closing_delimiter,
                    contentName: code[:name],
                    beginCaptures: {
                        "1" => in_substitution[operator],
                        "2" => in_substitution[quote],
                        "3" => first_part,
                        "4" => in_substitution[quote],
                    },
                    endCaptures: { "1" => in_substitution[quote], "2" => in_substitution[modifiers] },
                    patterns: code[:patterns],
                },
                # has no scope around both parts, so that code in the second part isn't nested in the scope of the regex
                {
                    begin: "#{quote_like}(s)#{multiline_delimiter}",
                    end: closing_delimiter,
                    beginCaptures: { "1" => in_substitution[operator], "2" => in_substitution[quote] },
                    endCaptures: { "1" => in_substitution[quote], "2" => in_substitution[modifiers] },
                    patterns: [
                        # the first part, up to the delimiter in the middle
                        {
                            begin: "\\G(?<=(.))",
                            end: "\\1",
                            name: first_part[:name],
                            endCaptures: { "0" => quote },
                            patterns: [comment_without[multiline_delimiters.keys.join], regexp],
                        },
                        # the second part, which starts right behind the first, so that "(?<=(.))" takes the delimiter in the middle
                        # code or text that ends on its line, told apart by the modifiers
                        { match: "(?<=(.))(#{up_to[1]})(?=\\1[a-z]*e)", captures: { "2" => code } },
                        { match: "(?<=(.))(#{up_to[1]})(?=\\1)", captures: { "2" => { name: "#{substitution}.format.simple_delimiter.perl", patterns: interpolated } } },
                        # takes a second part with several lines for code, for the same reason as the rule above
                        { begin: "(?<=(.))", end: "(?=\\1)", contentName: code[:name], patterns: code[:patterns] },
                    ],
                },
                substitution_in_brackets["s"],
            ]
        }
        # skips escapes, because they can hide a bracket
        characters = ->(kind) { [{ match: "\\\\." }, *([{ include: "#nested_#{kind}" }] if kind != "simple")] }
        transliteration_in_brackets = ->(name) { in_two_brackets[name, substitution, characters, characters] }
        transliteration_on_one_line = ->(names) do
            { match: "#{two_parts[names]}([a-z]*)", name: "#{substitution}.perl", captures: { "1" => operator, "2" => quote, "4" => quote, "6" => quote, "7" => modifiers } }
        end
        grammar[:transliteration] = { patterns: [transliteration_on_one_line["tr|y"], transliteration_in_brackets["tr|y"]] }
        # takes an operator alone at the end of its line for one whose brackets start on the next line, or for s and tr any delimiter,
        # because such a word is hardly ever anything else
        # starts at the end of the line, because a rule can't look back at the line before, and ends right at the start of the next line when
        # no bracket follows there, or for s and tr no delimiter
        # leaves out operators behind a delimiter, because the "s" in /a/s is a modifier
        before_operator = "^[^#]*(?:^|[\\s(,;{=~])"
        # checks the last character of the line first, for the same reason as at :regex_on_next_line
        on_next_line = ->(names, patterns, delimiters = "[\\[({<]") do
            last_letters = names.split("|").map { |name| name[-1] }.join
            { begin: "#{line_end}(?<=[#{last_letters}\\s]\\n)(?<=#{before_operator}(?:#{names})\\s*\\n)", end: "^(?!\\s*#{delimiters})|(?<=\\S)", patterns: patterns }
        end
        any_delimiter = "[^\\s\\w#]"
        # gives the operator alone the scope of what it starts as well, like it has in front of its delimiter
        operator_alone = ->(names, scope) do
            { match: "(?=(?:#{names})\\s*$)(?<=#{before_operator})(?:#{names})", name: "#{scope}.perl #{operator[:name]}" }
        end
        # the qq, qx, and q or qw strings in brackets from "modified.tmLanguage.json", started at the bracket instead of the operator
        legacy_rules = JSON.parse(File.read("./main/modified.tmLanguage.json"))["repository"]
        q_strings_in_brackets = ->(numbers) do
            legacy_rules.values_at(*numbers.map { |n| "anon_pattern_#{n}" })
                .map { |rule| rule.merge("begin" => rule["begin"].sub(/\A(?:\(\?<!->\))?\\bq[qwx]?\??\\s\*/) { "\\G\\s*" }) }
        end
        grammar[:operator_alone] = {
            patterns: [
                *regex_operators.map { |name, scope| operator_alone[name, scope] },
                operator_alone["s|tr|y", substitution],
                { match: "(?=q[qwx]?\\s*$)(?<=#{before_operator})q[qwx]?", name: "string.quoted.other.q.perl punctuation.definition.string.begin.perl" },
            ]
        }
        grammar[:quote_like_on_next_line] = {
            patterns: [
                *regex_operators.map { |name, scope| on_next_line[name, regex_in_brackets[nil, scope]] },
                on_next_line["s", [substitution_in_brackets[nil], *substitution_on_one_line[nil]], any_delimiter],
                on_next_line["tr|y", [transliteration_in_brackets[nil], transliteration_on_one_line[nil]], any_delimiter],
                on_next_line["qq", q_strings_in_brackets[50..53]],
                on_next_line["qx", q_strings_in_brackets[54..57]],
                on_next_line["q|qw", q_strings_in_brackets[58..61]],
            ]
        }
    #
    # builtins
    # 
        grammar[:special_identifiers] = [
            Pattern.new(match: /\$\^[A-Z^_?\[\]]/, tag_as: "variable.language.special.caret"),
            Pattern.new(match: variableBounds[/undef/], tag_as: "constant.language.undef"),
        ]
            
    #
    # typeglobs
    #
        # only matches where Perl expects a value, because a "*" behind one is a multiplication: at the start of a line, behind an
        # operator or an opening bracket, and behind a lowercase word, which is mostly a function
        # takes no uppercase words, because those are mostly constants, like in "WIDTH *$height", and no builtins without arguments
        # checks for the "*" or "&" before this lookbehind, and limits how far back it looks, for the same reason as at the regexes
        value_expected = "(?<!#{no_argument_builtin}#{spaces_behind})(?<=(?:^|[^\\w\\s)\\]}\"'`]|#{function_behind})#{spaces_behind})"
        glob = ->(match) { { match: match, name: "variable.other.readwrite.global.glob.perl", captures: { "1" => { name: "punctuation.definition.variable.perl" } } } }
        star_as_value = "(?=\\*)#{value_expected}(\\*)"
        grammar[:typeglob] = {
            patterns: [
                glob["(?<=->|->\\s)(\\*(?:\\*|(?=\\{)))"],
                # takes the old package separator "'" in names, like Test::More's *isn't, whose "'" would otherwise start a string
                # takes only the "*" before "${", so that a variable like ${^LAST_FH} in *${^LAST_FH} is left to the variable rules
                glob["#{star_as_value}(?:(?=\\$?\\{)|(?:[a-zA-Z_$]|::)(?:[\\w$]|::|'(?=[a-zA-Z_]))*)"],
                # the typeglobs of punctuation variables, like *" and *^W, as in English.pm
                glob["#{star_as_value}(?:\\^[A-Z]|\\d+|[!\"%&'()+,\\-.\\/;<=>?@\\[\\]\\\\^`|~])(?=\\s|[;,)}{]|$)"],
            ]
        }
        # the same for "&", which is a bitwise "and" behind a value
        # also takes "&" right before a name behind the filehandle of print, printf or say, and behind a "}" and a space, as in
        # "print $fh &header()" and "grep { ... } &records(...)", because Perl reads both as calls (see "print $fh &sub" in toke.c)
        call_after_handle_or_block = "(?<=(?:(?:^|[^\\w$@%&*>:#])(?:print|printf|say)\\s{1,20}(?:\\$\\w{1,100}|[A-Z_]\\w{0,100})|\\})\\s{1,20})(?=&[a-zA-Z_:])"
        grammar[:ampersand_name] = {
            match: "(?=&)(?:#{value_expected}|#{call_after_handle_or_block})(&)(?:(?=\\$*\\{|\\$+(?:\\w|::))|(?:[a-zA-Z_]|::)(?:\\w|::)*)",
            name: "entity.name.function.call.perl",
            captures: { "1" => { name: "punctuation.definition.function.perl" } },
        }
        # names with the old package separator, like Internals'SvREFCNT, whose "'" would otherwise start a string
        # only takes names that start with a capital letter, because a "'" behind other words, like in eq'a', mostly starts a string, and
        # Test::More's isn't as the one common exception
        grammar[:old_package_separator] = in_patterns[match: "(?<![\\w$@%&*:'])(?:[A-Z]\\w*(?:(?:::|')\\w+)*'[a-zA-Z_]\\w*|isn't(?!\\w))"]
        # the filehandle "_" behind a file test, stat or lstat, which reuses the result of the last one, in the scope of STDERR and friends
        grammar[:stat_filehandle] = {
            match: "(?=_(?!\\w))(?<=(?:^|[^\\w-])-[rwxoRWXOezsfdlpSbcugktTBAMC]\\s{1,20}|\\bl?stat\\s{0,20}\\(?\\s{0,20})_",
            name: "support.function.perl",
        }
    #
    # words quoted by "=>" or by the braces of a hash subscript
    #
        # starts at the spaces before the word, because the rules for control flow keywords do too and would otherwise take "if =>" first
        # leaves out Foo::Bar, because "=>" doesn't quote names with "::"
        grammar[:word_before_fat_comma] = Pattern.new(/\s*+/).then(
            match: /(?<![\w$@%&*:])-?(?!\d)\w+(?=\s*=>)/,
            tag_as: "constant.other.key",
        )
        arrow = Pattern.new(match: /->/, tag_as: "keyword.operator.comparison") # the same as for other arrows
        # only matches behind a variable, an arrow or another subscript, because the word in a block, like in "sub { shift }", is code
        # starts with a lookahead for the first character, for the same reason as the version numbers
        grammar[:hash_subscript] = lookAheadFor(/[$@%*\-{]/).then(
            Pattern.new(
                match: /[$@%*](?:[\w:$]*\w(?:::)?|\^\w|[+\-!])/,
                # the operators are for the "*" in "$width *$size{x}"
                includes: [ :special_identifiers, :typeglob, :variable, :hash_variable, :operators ],
            ).or(
                arrow.then(/\s*/)
            ).or(
                lookBehindFor(/[\]}]|->[@%*]/)
            )
        ).then(
            match: /\{/,
            tag_as: "punctuation.section.curly-brackets",
        ).then(/\s*/).then(
            match: /-?(?!\d)\w+/,
            tag_as: "constant.other.key",
        ).then(/\s*/).then(
            match: /\}/,
            tag_as: "punctuation.section.curly-brackets",
        )
    #
    # operators
    #
        grammar[:keyword_operators] = [ Pattern.new(match: variableBounds[@tokens.that(:areOperatorAliases)], tag_as: "keyword.operator.alias.$match") ]
        # x is not in tokens.rb, because those operators also match inside words, and "prefix" or { x => 1 } are no repetition
        # only takes an x before a "(" when a value stands in front of it, because it is a function call otherwise
        grammar[:repetition] = Pattern.new(
            match: /(?<!->)\bx(?=\d+\b|\b)(?!\d*\s*(?:=>|\}|\())|(?<=[\w"'`)\]}]|[\w"'`)\]}]\s)x(?=\s*\()/,
            tag_as: "keyword.operator.arithmetic",
        ).maybe(
            match: /\d+/,
            tag_as: "constant.numeric.decimal",
        )
        # leaves a "%" after a "}" to :hash_variable, because "map { ... } %$hash" is far more common than "$hash{key} %$number"
        grammar[:modulus] = Pattern.new(
            Pattern.new(
                match: /[$@][\w:$#]*\w/,
                includes: [ :variable ],
            ).or(
                lookBehindFor(/[)\]]/)
            )
        ).then(/\s*/).then(
            match: /%(?!=)/,
            tag_as: "keyword.operator.arithmetic",
        )
        # takes a "<" for the start of a read or a pattern where no term stands before it, at the start of a line, and behind the words that
        # often stand before one, because "<" behind other words is mostly a comparison
        # takes the statement modifiers and word operators only behind a space, because in $hash{if} < 5 they are a key
        # allows spaces back to the start of the line, because the rule for leading tabs takes an indentation of 4 spaces first
        read_before = %w[print say return unlink sort reverse scalar]
        read_after_space = %w[while until for foreach if unless and or not eq ne lt gt le ge cmp]
        read_expected = "(?=\\s{0,20}<)(?:(?<![\\s\\w<)\\]])|(?<=^\\s{1,200})|(?<=(?:^|[^\\w$@%&>:])(?:#{read_before.join("|")}))|(?<=\\s(?:#{read_after_space.join("|")})))\\s{0,20}"
        # Perl reads the pattern in <*.c *.h> like a double-quoted string, but takes <STDIN>, <$handle> and <> for reads from a handle
        grammar[:file_glob] = in_patterns[
            match: "#{read_expected}(<)((?!\\$?[\\w:]*>)(?![<=\\s])(?:[^<>;\\n-]|-(?!>))+)(>)",
            captures: {
                "1" => { name: "punctuation.definition.string.begin.perl string.quoted.other.glob.perl" },
                "2" => { name: "string.quoted.other.glob.perl", patterns: interpolated },
                "3" => { name: "punctuation.definition.string.end.perl string.quoted.other.glob.perl" },
            },
        ]
        # leaves out the word operators, like "eq" and "and", which :keyword_operators takes
        symbol_operators = ->(*adjectives, scope) { Pattern.new(match: @tokens.that(*adjectives, not(:areOperatorAliases)), tag_as: scope) }
        grammar[:operators] = [
            :file_glob,
            # only matches with the closing ">" on the same line, because "<" in "$hash{size} < 5" would otherwise start a range that never ends
            {
                begin: "#{read_expected}(<)(?=(?![<=\\s])(?:[^<>;-]|-(?!>))*>)",
                end: ">",
                beginCaptures: { "1" => { name: "punctuation.separator.readline.perl" } },
                endCaptures: { "0" => { name: "punctuation.separator.readline.perl" } },
                name: "meta.readline.perl",
                patterns: [{ include: "$self" }],
            },
            symbol_operators[:areComparisonOperators, "keyword.operator.comparison"],
            symbol_operators[:areAssignmentOperators, "keyword.operator.assignment"],
            symbol_operators[:areLogicalOperators, "keyword.operator.logical"],
            symbol_operators[:areArithmeticOperators, not(:areAssignmentOperators), "keyword.operator.arithmetic"],
            symbol_operators[:areBitwiseOperators, not(:areAssignmentOperators), "keyword.operator.bitwise"],
            symbol_operators[:areOperators, "keyword.operator"],
            # ":" is not in tokens.rb, because those operators also match inside "::"
            Pattern.new(match: /(?<!:):(?!:)/, tag_as: "keyword.operator"),
        ]
    #
    # state
    #
        grammar[:storage_declares] = Pattern.new(match: /\b(?:my|our|local|state)\b/, tag_as: "storage.modifier.$match")
    #
    # punctuation
    #
        grammar[:semicolon] = Pattern.new(match: /;/, tag_as: "punctuation.terminator.statement")
        grammar[:comma] = Pattern.new(match: /,/, tag_as: "punctuation.separator.comma")
        # unknown/other
        grammar[:square_brackets] = bracketed(/\[/, /\]/, "punctuation.section.square-brackets")
        grammar[:curly_brackets] = bracketed(/\{/, /\}/, "punctuation.section.curly-brackets")
        grammar[:parentheses] = bracketed(/\(/, /\)/, "punctuation.section.parens")
        grammar[:punctuation] = [
            :semicolon,
            :comma,
            :square_brackets,
            :curly_brackets,
            :parentheses,
        ]
    # 
    # imports
    # 
        grammar[:using_statement] = PatternRange.new(
            tag_as: "meta.import",
            start_pattern: Pattern.new(
                Pattern.new(
                    match: /(?<![\w$@%&*:>-])use\b/,
                    tag_as: "keyword.other.use"
                ).then(std_space).then(
                    Pattern.new(
                        match: /v?\d[\w.]*/,
                        tag_as: "constant.numeric.version",
                    ).or(
                        match: /[\w\.]+/,
                        tag_as: "entity.name.package",
                    )
                )
            ),
            # also ends at the bracket around it, like in "BEGIN { use Foo }"
            end_pattern: grammar[:semicolon].or(lookAheadFor(/\}/)),
            includes: [
                Pattern.new(
                    match: /::/,
                    tag_as: "punctuation.separator.resolution"
                ),
                # has to come before the general rules, because the parts of a package name can be keywords, like in Foo::sort
                Pattern.new(
                    match: /(?<=::)\w+/,
                    tag_as: "entity.name.package",
                ),
                # has a rule of its own because of the variables, like in "use vars qw( $x @y )"
                PatternRange.new(
                    tag_as: "string.quoted.other.q-paren",
                    start_pattern: Pattern.new(
                        match: /\bqw\s*\(/,
                        tag_as: "punctuation.definition.string.begin",
                    ),
                    end_pattern: Pattern.new(
                        match: /\)/,
                        tag_as: "punctuation.definition.string.end",
                    ),
                    includes: [
                        :variable,
                        :hash_variable,
                    ]
                ),
                # colors "-word" as a string, like in "use Mojo::Base -strict", because Perl reads it as "-word" unless a sub of that name is
                # declared, which import lists practically never refer to
                Pattern.new(
                    match: /(?<=[\s,(\[]|=>)-[a-zA-Z_]\w*\b(?!\s*\()/,
                    tag_as: "constant.other.key",
                ),
                :$initial_context,
            ]
        )
    # 
    # control flow
    # 
        grammar[:control_flow] = [
            :if_statement,
            :elsif_statement,
            :else_statement,
            :while_statement,
            :for_statement,
        ]
        grammar[:if_statement]    = c_style_control("if")
        grammar[:elsif_statement] = c_style_control("elsif")
        grammar[:else_statement]  = c_style_control("else", followed_by: /(?=\{|$)/)
        grammar[:while_statement] = c_style_control("while")
        grammar[:for_statement]   = c_style_control("for", followed_by: /(?=\(|$|(?:my|our|state)\b|\\?\$\w+\s*\()/)
    # 
    # newer keywords
    #
        # match these only with the code that follows the keyword, because subs often have the same names, like in any(@list) or class($x)
        not_in_a_name = Pattern.new(/(?<![a-zA-Z0-9_:$@%&])/)
        attribute = Pattern.new(
            match: /:/,
            tag_as: "punctuation.definition.attribute entity.name.attribute"
        ).then(std_space).then(
            match: @variable,
            tag_as: "entity.name.attribute",
        ).then(std_space)
        grammar[:newer_keywords] = [
            Pattern.new(
                match: not_in_a_name.then(/(?:try|catch|finally|defer)(?=\s*(?:\{|$))|catch(?=\s*\(.*\)\s*(?:\{|$))/),
                tag_as: "keyword.control",
            ),
            Pattern.new(
                match: not_in_a_name.then(/(?:any|all)(?=\s*\{)/),
                tag_as: "support.function",
            ),
            Pattern.new(
                match: /(?<=[\s)\]}])isa(?=\s+[a-zA-Z_$(:])/,
                tag_as: "keyword.operator.alias.isa",
            ),
        ]
        grammar[:newer_keyword_statements] = [
            # goes on to the block, the ";" or the value, to take the attributes in between, like :isa(Base) and :param
            PatternRange.new(
                start_pattern: not_in_a_name.then(
                    match: /class|role/,
                    tag_as: "keyword.control",
                ).then(/\s+/).then(
                    match: /[a-zA-Z_]\w*(?:::\w+)*/,
                    tag_as: "entity.name.type.class",
                ).then(/(?=\s*(?:[;{]|:(?!:)|$)|\s+v?\d)/),
                end_pattern: lookAheadFor(/[;{]/).or(/$/),
                includes: [ attribute, :$initial_context ],
            ),
            PatternRange.new(
                start_pattern: Pattern.new(match: not_in_a_name.then(/field(?=\s+[$@%]\w)/), tag_as: "storage.modifier"),
                end_pattern: lookAheadFor(/[;{=]|\/\/=|\|\|=/).or(/$/),
                includes: [ attribute, :$initial_context ],
            ),
        ]
    #
    # moose keywords
    #
        # match these only at the start of a line and with typical arguments, because subs and hash keys often have the same names, like in before($x) or with => 1
        grammar[:moose_keywords] = Pattern.new(/^\s*/).then(
            match: /has|extends|with|before|after|around|override|augment|requires|excludes|subtype|coerce|enum/,
            tag_as: "support.function",
        ).then(/(?=\s+(?:['"\[$]|qw\b|\w+\s*=>))/)
    #
    # function definition
    # 
        # see https://perldoc.perl.org/perlsub.html
        grammar[:parameters] = bracketed(/\(/, /\)/, "punctuation.section.parameters", [:parameter_without_name, :$initial_context])
        prototype_sigil = "variable.other.readwrite.global.prototype.perl"
        # colors a prototype like a string, because its characters are a code for the arguments that the sub takes, not variables
        # takes only the parentheses behind "sub" and its name and in :prototype(...), because the ones behind "method" are a signature
        grammar[:prototype] = in_patterns[
            match: "(?=\\()(?<=(?:^|[^\\w$@%&])sub(?:\\s{1,20}[\\w:']{1,200})?\\s{0,20}|:prototype)(\\()[$@%&*+_;\\\\\\[\\]\\s]*(\\))",
            name: "string.quoted.other.prototype.perl",
            captures: { "1" => { name: "punctuation.definition.string.begin.perl" }, "2" => { name: "punctuation.definition.string.end.perl" } },
        ]
        # matches the "$" in things like ($self, $), because $) is a variable as well and would hide the end of the parameters
        grammar[:parameter_without_name] = { match: "(?=[$@%])(?<=[(,]#{spaces_behind})[$@%](?=\\s*[,)=])", name: prototype_sigil }
        grammar[:function_definition] = PatternRange.new(
            start_pattern: Pattern.new(
                match: Pattern.new(variableBounds[/sub/]).or(not_in_a_name.then(/method(?=\s+[a-zA-Z_]\w*\s*(?:[;{(]|:(?!:)|$)|\s*\{)/)),
                tag_as: "storage.type.sub",
            ).then(std_space).maybe(
                # takes the package with the name, as in "sub Some::Package::name" or the old "sub Some'name", because the "::" would otherwise start attributes
                match: variableBounds[/(?:::)?[a-zA-Z_]\w*(?:(?:::|'(?=[a-zA-Z_]))\w+)*/],
                tag_as: "entity.name.function.definition",
            ),
            end_pattern: Pattern.new(match: /\}/, tag_as: "punctuation.section.block.function").or(grammar[:semicolon]),
            includes: [
                PatternRange.new(
                    start_pattern: Pattern.new(match: /\{/, tag_as: "punctuation.section.block.function"),
                    end_pattern: lookAheadFor(/\}/),
                    includes: [ :$initial_context ],
                ),
                :prototype,
                :parameters,
                attribute,
                # todo: make this more restrictive
                :$initial_context
            ]
        )
        # the arguments in parentheses behind the name of a function or method
        arguments_behind = ->(name) do
            PatternRange.new(
                start_pattern: name.then(match: /\(/, tag_as: "punctuation.section.arguments"),
                end_pattern: Pattern.new(match: /\)/, tag_as: "punctuation.section.arguments"),
                includes: [ :$initial_context ]
            )
        end
        # see https://perldoc.perl.org/perlop.html#Quote-and-Quote-like-Operators
        quote_like_operators = %w[qq qw q m qr s tr y]
        # starts with a lookahead for the first character, for the same reason as the version numbers
        grammar[:function_call] = arguments_behind[
            lookAheadFor(/[a-zA-Z_]/).then(match: @variable, tag_as: "entity.name.function.call", word_cannot_be_any_of: quote_like_operators).then(std_space)
        ]
        # starts at the arrow, because the rules for quote-like operators would otherwise take "->q" first
        arrow_and_package = arrow.then(/\s*(?:[a-zA-Z_][a-zA-Z0-9_]*::)*/)
        grammar[:method_call] = [
            arguments_behind[arrow_and_package.then(match: part_of_a_variable, tag_as: "entity.name.function.call").then(/\s*/)],
            arrow_and_package.then(part_of_a_variable),
        ]
    #
    # Labels
    # 
        grammar[:label] = Pattern.new(
            # leaves out the quote-like operators, because these take the ":" for their delimiter
            Pattern.new(/^/).then(std_space).then(/(?!(?:#{quote_like_operators.join("|")}):)/).then(
                tag_as: "entity.name.label",
                match: @variable,
            ).then(@word_boundary).then(
                std_space
            ).then(
                match: Pattern.new(/:/).lookAheadToAvoid(/:/),
                tag_as: "punctuation.separator.label",
            )
        )

#
# Save
#
name = "perl"
dir = "./syntaxes"
Dir.mkdir(dir) unless File.exist?(dir)
grammar.save_to(
    syntax_name: name,
    syntax_dir: dir,
    tag_dir: dir,
)