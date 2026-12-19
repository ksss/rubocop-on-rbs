# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Mixin
        # Shared implementation of `RBS/Style/InitializeReturnType` and `RBSInline/Style/InitializeReturnType`.
        # @rbs module-self: RuboCop::Cop::Base
        # @rbs module-self: RuboCop::RBS::CopHelper
        module InitializeReturnType
          MSG = '`#initialize` method should return `void`'

          #: (::RBS::AST::Members::MethodDefinition | ::RBS::AST::Ruby::Members::DefMember decl) -> void
          def check_def(decl)
            return unless decl.name == :initialize
            return unless decl.kind == :instance
            return if decl.overloading?

            decl.overloads.each do |overload|
              return_type = overload.method_type.type.return_type
              next if return_type.is_a?(::RBS::Types::Bases::Any)
              next if return_type.is_a?(::RBS::Types::Bases::Void)
              next unless return_type.location

              range = location_to_range(return_type.location)
              add_offense(range) do |corrector|
                corrector.replace(with_parentheses(range), 'void')
              end
            end
          end

          private

          # The location of a type does not include its parentheses, as in `-> (nil | false)`.
          # A `(` before the return type is always for grouping, because the return type follows `->`.
          #: (::Parser::Source::Range range) -> ::Parser::Source::Range
          def with_parentheses(range)
            source = range.source_buffer.source
            begin_pos = range.begin_pos
            end_pos = range.end_pos
            loop do
              before = begin_pos.positive? ? source.rindex(/\S/, begin_pos - 1) : nil
              after = source.index(/\S/, end_pos)
              break unless before && after && source[before] == '(' && source[after] == ')'

              begin_pos = before
              end_pos = after + 1
            end
            range.with(begin_pos:, end_pos:)
          end
        end
      end
    end
  end
end
