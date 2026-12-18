# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Layout
        # @example default
        #   # bad
        #   def foo:() -> void
        #          |  () -> void
        #
        #   # good
        #   def foo: () -> void
        #          | () -> void
        class SpaceBeforeOverload < RuboCop::RBS::CopBase
          extend AutoCorrector

          MSG = 'Use one space before overload.'

          SEPARATOR_TYPES = { ':' => :pCOLON, '|' => :pBAR }.freeze

          # @rbs decl: ::RBS::AST::Members::MethodDefinition
          def on_rbs_def(decl)
            decl.overloads.each_with_index do |overload, i|
              loc = overload.method_type.location or next
              overload_char = i == 0 ? ':' : '|'
              check(loc, overload_char)
            end

            if decl.overloading?
              loc = decl.location or return
              overloading_loc = loc[:overloading] or return
              overload_char = decl.overloads.length == 0 ? ':' : '|'
              check(overloading_loc, overload_char)
            end
          end

          private

          # @rbs loc: ::RBS::Location[bot, bot]
          def check(loc, overload_char)
            tokens = processed_rbs_source.tokens
            type = SEPARATOR_TYPES.fetch(overload_char)
            index = processed_rbs_source.token_index(loc.start_pos) or return
            char_index = (index - 1).downto(0).find { |i| tokens[i].type == type } or return
            char_start_pos = tokens[char_index].location.start_pos

            word_after_char_pos = start_pos_after(tokens, char_index) or return

            if char_start_pos + 2 != word_after_char_pos
              char = range_between(char_start_pos, char_start_pos + 1)
              add_offense(char) do |corrector|
                range = range_between(char_start_pos + 1, word_after_char_pos)
                corrector.replace(range, ' ')
              end
            end
          end

          # Start position of the first non-whitespace character after `tokens[index]`.
          #: (Array[::RBS::Parser::Token] tokens, Integer index) -> Integer?
          def start_pos_after(tokens, index)
            ((index + 1)...tokens.length).each do |i|
              token = tokens[i]
              next if token.type == :tTRIVIA
              return nil if token.type == :pEOF

              return token.location.start_pos
            end
            nil
          end
        end
      end
    end
  end
end
