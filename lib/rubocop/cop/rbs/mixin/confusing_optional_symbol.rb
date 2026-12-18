# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Mixin
        # Shared implementation of `RBS/Lint/ConfusingOptionalSymbol` and `RBSInline/Lint/ConfusingOptionalSymbol`.
        # @rbs module-self: RuboCop::Cop::Base
        # @rbs module-self: RuboCop::RBS::CopHelper
        module ConfusingOptionalSymbol
          MSG = '`%<source>s` is confusing. Did you mean `%<symbol>s?` or `%<symbol>s | nil`?'

          #: (::RBS::AST::Members::MethodDefinition | ::RBS::AST::Ruby::Members::DefMember decl) -> void
          def check_def(decl)
            decl.overloads.each do |overload|
              overload.method_type.each_type do |type|
                check_type(type)
              end
            end
          end

          #: (untyped member) -> void
          def check_member(member)
            type = member.type
            check_type(type) if type&.location
          end

          #: (::RBS::Types::t type) -> void
          def check_type(type)
            on_type([::RBS::Types::Optional], type) do |optional|
              next unless optional.is_a?(::RBS::Types::Optional)

              check_optional(optional)
            end
          end

          #: (::RBS::Types::Optional optional) -> void
          def check_optional(optional)
            literal = optional.type
            return unless literal.is_a?(::RBS::Types::Literal) && literal.literal.is_a?(Symbol)

            location = optional.location or return
            literal_location = literal.location or return
            # `(:sym)?` starts at `(`, so the symbol is not confusing.
            return unless location.start_pos == literal_location.start_pos

            symbol = literal_location.source
            return unless symbol_with_question?(symbol)

            message = format(MSG, source: location.source, symbol: symbol)
            add_offense(location_to_range(location), message: message)
          end

          # Whether `:sym?` is also a symbol literal, e.g. `:sym?` but not `:sym!?`.
          #: (String symbol) -> bool
          def symbol_with_question?(symbol)
            type = ::RBS::Parser.parse_type("#{symbol}?")
            type.is_a?(::RBS::Types::Literal)
          rescue ::RBS::ParsingError
            false
          end
        end
      end
    end
  end
end
