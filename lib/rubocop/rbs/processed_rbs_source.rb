# frozen_string_literal: true

module RuboCop
  module RBS
    # Fake for RuboCop::ProcessedSource
    class ProcessedRBSSource
      # @rbs @tokens: ::Array[::RBS::Parser::Token]?

      attr_reader :raw_source #: String
      attr_reader :source
      attr_reader :buffer #: ::RBS::Buffer
      attr_reader :directives #: ::Array[::RBS::AST::Directives::t]
      attr_reader :decls #: ::Array[::RBS::AST::Declarations::t]
      attr_reader :error #: ::RBS::ParsingError?

      #: (::RBS::Buffer source) -> void
      def initialize(source)
        @raw_source = source.content
        @buffer, @directives, @decls = ::RBS::Parser.parse_signature(source)
        @error = nil
        @tokens = nil
      rescue ::RBS::ParsingError => e
        @error = e
      end

      def valid_syntax?
        @error.nil?
      end

      #: () -> ::Array[::RBS::Parser::Token]
      def tokens
        @tokens ||= ::RBS::Parser.lex(buffer).value
      end

      # Index of the first token that starts at or after `pos` (a character offset).
      # Use this instead of searching `raw_source` by character offset, which is slow
      # when the source contains non-ASCII characters.
      #: (Integer pos) -> Integer?
      def token_index(pos)
        tokens.bsearch_index { |token| token.location.start_pos >= pos }
      end

      # Non-trivia tokens inside `location`, followed by a `pEOF` token at its end:
      # the same shape as lexing `location.source` alone, but with absolute positions
      # and without lexing again.
      #: (::RBS::Location[untyped, untyped] location) -> Array[::RBS::Parser::Token]
      def tokens_in(location)
        start_index = token_index(location.start_pos) || tokens.length
        end_index = token_index(location.end_pos) || tokens.length
        result = (tokens[start_index...end_index] || []).reject { |token| token.type == :tTRIVIA }
        eof = ::RBS::Location.new(buffer, location.end_pos, location.end_pos)
        result << ::RBS::Parser::Token.new(type: :pEOF, location: eof)
      end
    end
  end
end
