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
                corrector.replace(range, 'void')
              end
            end
          end

          private

          #: (Symbol name) -> bool
          def setter?(name)
            name.end_with?('=') && !NON_SETTER_METHODS.include?(name)
          end
        end
      end
    end
  end
end
