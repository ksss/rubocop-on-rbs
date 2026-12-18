# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Layout
        # Checks for missing spaces around braces in method definitions.
        #
        # @example
        #   # bad
        #   def bar: (){() -> void}-> void
        #
        #   # good
        #   def bar: () { () -> void } -> void
        #
        class SpaceAroundBraces < RuboCop::RBS::CopBase
          extend AutoCorrector

          # @sig decl: ::RBS::AST::Members::MethodDefinition
          def on_rbs_def(decl)
            location = decl.location or return
            paren_level = 0
            tokens = processed_rbs_source.tokens_in(location)
            ([nil] + tokens).each_cons(3) do |before, token, after|
              next unless token && after

              case token.type
              when :pLPAREN # '('
                paren_level += 1
              when :pRPAREN # ')'
                paren_level -= 1
              when :pLBRACE # '{'
                next unless before&.type != :pQUESTION # '?'
                next unless (after.type == :pLPAREN || after.type == :pARROW)
                next unless paren_level == 0

                check_around_space(before, token, after)
              when :pRBRACE # '}'
                next unless after.type == :pARROW
                next unless paren_level == 0

                check_around_space(before, token, after)
              end
            end
          end

          def check_around_space(before, token, after)
            return unless before.nil? || before.location.end_line == token.location.start_line
            return unless token.location.end_line == after.location.start_line

            brace = location_to_range(token.location)
            # Not `token.location.source`, which slices the file by character offset.
            char = token.type == :pLBRACE ? '{' : '}'

            if before && (before.location.end_pos + 1 != token.location.start_pos)
              add_offense(brace, message: "Use one space before `#{char}`.") do |corrector|
                corrector.replace(range_between(before.location.end_pos, token.location.start_pos), ' ')
              end
            end

            if token.location.end_pos + 1 != after.location.start_pos
              add_offense(brace, message: "Use one space after `#{char}`.") do |corrector|
                corrector.replace(range_between(token.location.end_pos, after.location.start_pos), ' ')
              end
            end
          end
        end
      end
    end
  end
end
