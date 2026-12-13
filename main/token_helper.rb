require 'json'
require 'yaml'
require 'set'
require 'deep_clone' # gem install deep_clone
require 'pathname'

#
# this is to help make patterns lik "tokens.that(:areWords, !:areControlFlow)"
#
class TokenHelper
    attr_accessor :tokens
    def initialize(tokens)
        @tokens = tokens
    end


    def tokensThat(*adjectives)
        matches = @tokens.select do |token|
            adjectives.all? do |adjective|
                adjective.is_a?(NegatedSymbol) ? token[adjective.to_sym] != true : token[adjective] == true
            end
        end
        # sort from longest to shortest
        matches.sort do |token1, token2|
            token2[:representation].length - token1[:representation].length
        end
    end

    def representationsThat(*adjectives)
        tokensThat(*adjectives).map { |token| token[:representation] }
    end

    def that(*adjectives)
        representations = representationsThat(*adjectives)
        return Pattern.new(//) if representations.empty?
        # oneOf has problems (as of 2024-07)
        Pattern.new(/(?:#{representations.map { |each| Regexp.escape(each) }.join('|')})/)
    end
end

#
# These monkey patch the builtin Symbol to allow for easy negation
#
# (not the greatest developer pattern, but makes it more readable in main.rb)
class NegatedSymbol
    def initialize(a_symbol)
        @symbol = a_symbol
    end
    def to_s
        "not(#{@symbol})"
    end
    def to_sym
        @symbol
    end
end

class Symbol
    def !@
        NegatedSymbol.new(self)
    end
end
