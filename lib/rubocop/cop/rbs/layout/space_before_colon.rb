# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Layout
        # @example default
        #   # bad
        #   def foo : () -> void
        #
        #   # good
        #   def foo: () -> void
        class SpaceBeforeColon < RuboCop::RBS::CopBase
          extend AutoCorrector

          MSG = 'Avoid using spaces before `:`.'

          # @sig decl: ::RBS::AST::Members::MethodDefinition
          def on_rbs_def(decl)
            loc = decl.location or return
            tokens = processed_rbs_source.tokens
            def_index = processed_rbs_source.token_index(loc.start_pos) or return
            colon_index = (def_index...tokens.length).find { |i| tokens[i].type == :pCOLON } or return
            colon_start_pos = tokens[colon_index].location.start_pos

            word_before_colon_end_pos = end_pos_before(tokens, colon_index) or return

            if word_before_colon_end_pos != colon_start_pos
              colon = range_between(colon_start_pos, colon_start_pos + 1)
              add_offense(colon) do |corrector|
                range = range_between(
                  word_before_colon_end_pos,
                  colon_start_pos,
                )
                corrector.remove(range)
              end
            end
          end

          private

          # End position of the last non-whitespace character before `tokens[index]`.
          #: (Array[::RBS::Parser::Token] tokens, Integer index) -> Integer?
          def end_pos_before(tokens, index)
            (index - 1).downto(0) do |i|
              token = tokens[i]
              next if token.type == :tTRIVIA

              end_pos = token.location.end_pos
              # A comment token keeps trailing whitespace.
              end_pos -= token.location.source[/\s*\z/].to_s.length if token.comment?
              return end_pos
            end
            nil
          end
        end
      end
    end
  end
end
