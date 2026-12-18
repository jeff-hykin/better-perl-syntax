# Puts families of rules in the main context behind one regex each, because VS Code tokenizes faster the fewer regexes a context has,
# and the less work each of them does where it doesn't match.
#
# VS Code has two tokenizers. vscode-oniguruma searches a line under 1000 bytes with an Oniguruma RegSet, which looks ahead from the
# current position for each regex of the context, up to the end of the line where nothing fits, at every step of the tokenizer, also
# when another regex matches right there. So every regex in the main context costs time at every step, also in every bracket and
# block, which include the main context. The WebAssembly build of vscode-textmate ("editor.textMateWebAssembly") remembers where each
# regex matches next on a line, and skips a regex wherever the byte at hand can't start it. It only knows these bytes for a regex that
# starts with a fixed string or with a class of ASCII characters, and tries any other regex at every position of a line. So there a
# regex costs most where it is tried and fails late, and several regexes that can start anywhere are cheaper as one.
#
# A gate is a range that starts, without taking any text, where one of its rules matches, holds these rules, and ends again right after
# the one that matched. Its start is a check that is cheap to fail, followed by a lookahead for any of the rules. The rules then match
# exactly where and in the order they did without the gate, as long as the check holds wherever one of them can match, and the gate's
# range adds no scope. A family of match rules becomes one match rule instead.

# a placeholder for the lookahead of a gate's start, replaced by GateFamilies once the rules have their final regexes
GATE_PLACEHOLDER = "(?=GATE)"

# Returns a gate for the given rules. start is a regex that takes no text and matches wherever one of the rules can match, like a
# lookahead for the characters they can start with. Give it characters without "\s", "\w" or "\d" where possible, because Oniguruma
# only skips ahead to the characters of a class when all of them are ASCII.
# A rule is the name of a rule, or another gate, whose start then stands in front of its own rules in the regex of the gate around it,
# so that several families with different starts share one regex.
def gate(start, *rules)
    {
        begin: "#{start}#{GATE_PLACEHOLDER}",
        # "\G" is the position where the gate started, so this ends the gate wherever its rule has taken it
        end: "(?!\\G)",
        patterns: rules.map { |rule| rule.is_a?(Hash) ? rule : { include: "##{rule}" } },
    }
end

class GateFamilies < GrammarTransform
    def post_transform(grammar_hash)
        @repository = grammar_hash[:repository]
        grammar_hash[:patterns].map! do |rule|
            next rule unless gate?(rule)
            @group_count = 0
            @captures = {}
            includes = includes_of(rule)
            if includes.flat_map { |included| members(included) }.all? { |member| field(member, :match) }
                { match: start_of(rule) + one_of(rule, true), captures: @captures }
            else
                rule.merge(begin: "#{start_of(rule)}(?=#{one_of(rule, false)})", patterns: includes)
            end
        end
        grammar_hash
    end

    private

    def field(rule, key)
        rule[key] || rule[key.to_s]
    end

    def gate?(rule)
        field(rule, :begin)&.end_with?(GATE_PLACEHOLDER)
    end

    def start_of(gate)
        start = field(gate, :begin).delete_suffix(GATE_PLACEHOLDER)
        raise "the start of a gate can't have groups, like #{start}" unless shift_backreferences(start, 0)[1] == 0
        start
    end

    # the rules of a gate and of the gates inside of it, in their order, as the tokenizer needs them inside the gate's range
    def includes_of(gate)
        field(gate, :patterns).flat_map { |rule| gate?(rule) ? includes_of(rule) : [rule] }
    end

    # the rules with a regex that vscode-textmate searches for a rule, in its order
    def members(rule)
        if (included = field(rule, :include))
            raise "a gate can't hold #{included}" unless included.start_with?("#")
            name = included.delete_prefix("#")
            return members(@repository[name.to_sym] || @repository[name])
        end
        return [rule] if field(rule, :match) || field(rule, :begin)
        raise "a gate can't hold the name of #{rule}" if field(rule, :name) || field(rule, :contentName)
        (field(rule, :patterns) || []).flat_map { |inner| members(inner) }
    end

    # Returns a regex that matches where one of the gate's rules does: the regexes of its rules as alternatives, and for a gate inside
    # of it, that gate's start in front of its own alternatives.
    # With captures, it puts a group around each regex for the name of its rule, and another one for its capture 0, and collects the
    # captures of all rules under their new numbers, for one match rule with the same scopes as the single rules.
    def one_of(gate, with_captures)
        alternatives = field(gate, :patterns).flat_map do |rule|
            next ["#{start_of(rule)}#{one_of(rule, with_captures)}"] if gate?(rule)
            members(rule).map { |member| alternative(member, with_captures) }
        end
        "(?:#{alternatives.join("|")})"
    end

    def alternative(rule, with_captures)
        wrappers = []
        wrappers = [field(rule, :name) && { name: field(rule, :name) }, field(rule, :captures)&.then { |c| c["0"] || c[:"0"] }].compact if with_captures
        regex, groups = shift_backreferences(field(rule, :match) || field(rule, :begin), @group_count + wrappers.length)
        if with_captures
            # the number that a group of this rule has in the regex of the gate, where the first group around the rule stands for group 0
            new_number = ->(number) do
                raise "a gate can't merge a name with $0 in a rule without a name, like #{rule}" if number == 0 && wrappers.empty?
                @group_count + (number == 0 ? 1 : wrappers.length + number)
            end
            wrappers.each_with_index { |wrapper, index| @captures[(@group_count + 1 + index).to_s] = renumber_name(wrapper, new_number) }
            (field(rule, :captures) || {}).each do |number, capture|
                @captures[new_number[number.to_s.to_i].to_s] = renumber_name(capture, new_number) unless number.to_s == "0"
            end
        end
        @group_count += wrappers.length + groups
        "(?:#{"(" * wrappers.length}#{regex}#{")" * wrappers.length})"
    end

    # Returns the capture with the groups that its name refers to, like the "$0" in "storage.modifier.$0.perl", changed to their new
    # numbers.
    def renumber_name(capture, new_number)
        name = field(capture, :name)
        return capture unless name&.include?("$")
        raise "a gate can't merge the name #{name}" if name.include?("${")
        renumbered = name.gsub(/\$(\d+)/) { "$#{new_number[$1.to_i]}" }
        capture.to_h { |key, value| [key, key.to_s == "name" ? renumbered : value] }
    end

    # Returns the regex with its numbered backreferences shifted by the given number, so that it can follow other regexes in an
    # alternation, and the number of its capture groups.
    # Refuses "\G", because it means the start of the gate inside of it, and named groups and backreferences, whose names could clash
    # with those of the other rules.
    def shift_backreferences(regex, offset)
        result = +""
        groups = 0
        in_class = 0
        position = 0
        while position < regex.length
            char = regex[position]
            if char == "\\"
                escaped = regex[position + 1]
                if in_class == 0 && escaped =~ /[1-9]/
                    digits = regex[position + 1..][/\A\d+/]
                    result << "\\k<#{digits.to_i + offset}>"
                    position += 1 + digits.length
                    next
                end
                raise "a gate can't hold #{regex}" if in_class == 0 && escaped =~ /[Gkg]/
                result << regex[position, 2]
                position += 2
                next
            end
            if char == "["
                in_class += 1
                # a "]" right at the start of a class, or behind its "^", is a character of it
                start = regex[position + 1..][/\A\^?\]?/]
                result << char << start
                position += 1 + start.length
                next
            end
            in_class -= 1 if char == "]" && in_class > 0
            if char == "(" && in_class == 0
                if regex[position + 1] != "?"
                    groups += 1
                elsif regex[position + 2] == "'" || regex[position + 2] == "P" || (regex[position + 2] == "<" && regex[position + 3] !~ /[=!]/)
                    raise "a gate can't hold #{regex}"
                end
            end
            result << char
            position += 1
        end
        raise "unbalanced brackets in #{regex}" unless in_class == 0
        [result, groups]
    end
end

# runs after the builder's own transforms, which give the rules their final regexes
Grammar.register_transform(GateFamilies.new, 250)
