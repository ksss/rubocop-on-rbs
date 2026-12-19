# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Mixin
        # Shared implementation of `RBS/Style/SetterReturnType` and `RBSInline/Style/SetterReturnType`.
        # @rbs module-self: RuboCop::Cop::Base
        # @rbs module-self: RuboCop::RBS::CopHelper
        module SetterReturnType
          MSG = 'Setter method should return `void`'

          # Operators also end with `=`, but they are not setters.
          # `[]=` works like a setter, but RBS core writes its return type (`def []=: (K, V) -> V`).
          NON_SETTER_METHODS = %i[== != <= >= === []=].freeze #: Array[Symbol]

          #: (::RBS::AST::Members::MethodDefinition | ::RBS::AST::Ruby::Members::DefMember decl) -> void
          def check_def(decl)
            return unless setter?(decl.name)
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

          # The location of a type does not include its parentheses, as in `-> (String | Symbol)`.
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

          #: (Symbol name) -> bool
          def setter?(name)
            name.end_with?('=') && !NON_SETTER_METHODS.include?(name)
          end
        end
      end
    end
  end
end
