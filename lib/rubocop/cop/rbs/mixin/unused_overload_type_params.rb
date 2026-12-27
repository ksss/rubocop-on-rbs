# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Mixin
        # Shared implementation of `RBS/Lint/UnusedOverloadTypeParams` and `RBSInline/Lint/UnusedOverloadTypeParams`.
        # @rbs module-self: RuboCop::Cop::Base
        # @rbs module-self: RuboCop::RBS::CopHelper
        module UnusedOverloadTypeParams
          MSG = 'Unused overload type variable - `%<variable>s`.'
          MSG_SINGLE_USE = 'Overload type variable `%<variable>s` is used only once. Use `%<replacement>s` instead.'

          #: (::RBS::AST::Members::MethodDefinition | ::RBS::AST::Ruby::Members::DefMember decl) -> void
          def check_def(decl)
            decl.overloads.each do |overload|
              next if overload.method_type.type_params.empty?

              type_params = overload.method_type.type_params.dup
              map = type_params.to_h { |param| [param.name, param] }
              type_params.each do |type_param|
                if type_param.upper_bound
                  used_variable_in_type(type_param.upper_bound) do |var|
                    map.delete(var.name)
                  end
                end
              end
              used_names = [] #: Array[Symbol]
              overload.method_type.each_type do |type|
                used_variable_in_type(type) do |var|
                  map.delete(var.name)
                  used_names << var.name
                end
              end
              single_uses = find_single_uses(overload.method_type, used_names)
              next if map.empty? && single_uses.empty?

              # Correct the whole overload at once, because the offenses share the type parameter list.
              correction = lambda do |corrector|
                correct_type_params(corrector, overload.method_type, map.values, single_uses)
              end
              map.each do |name, type_param|
                next unless type_param.location

                t = location_to_range(type_param.location[:name])
                add_offense(t, message: format(MSG, variable: name), &correction)
              end
              single_uses.each_key do |type_param|
                next unless type_param.location

                t = location_to_range(type_param.location[:name])
                message = format(MSG_SINGLE_USE, variable: type_param.name, replacement: replacement_source(type_param))
                add_offense(t, message:, &correction)
              end
            end
          end

          #: (::RBS::Types::t type) { (::RBS::Types::Variable) -> void } -> void
          def used_variable_in_type(type, &block)
            case type
            when ::RBS::Types::Variable
              yield type
            else
              type.each_type do |t|
                used_variable_in_type(t, &block)
              end
            end
          end

          private

          # A type variable relates types to each other.
          # When it appears only as the type of one parameter, it relates nothing.
          #: (::RBS::MethodType method_type, Array[Symbol] used_names) -> Hash[::RBS::AST::TypeParam, Parser::Source::Range]
          def find_single_uses(method_type, used_names)
            single_uses = {} #: Hash[::RBS::AST::TypeParam, Parser::Source::Range]
            method_type.type.each_param do |param|
              type = param.type
              next unless type.is_a?(::RBS::Types::Variable) && used_names.count(type.name) == 1

              type_param = method_type.type_params.find { |t| t.name == type.name } or next
              next if type_param.lower_bound_type
              # `[A < Array[B], B]` relates `A` and `B`.
              next if bound_names(method_type.type_params).include?(type.name)
              next if bound_names([type_param]).intersect?(method_type.type_param_names)

              location = type.location or next
              single_uses[type_param] = location_to_range(location)
            end
            single_uses
          end

          #: (Array[::RBS::AST::TypeParam] type_params) -> Array[Symbol]
          def bound_names(type_params)
            bounds = type_params.flat_map { |t| [t.upper_bound_type, t.lower_bound_type] }.compact
            bounds.flat_map { |bound| bound.free_variables.to_a }
          end

          # @rbs corrector: RuboCop::Cop::Corrector
          # @rbs method_type: ::RBS::MethodType
          # @rbs unused: Array[::RBS::AST::TypeParam]
          # @rbs single_uses: Hash[::RBS::AST::TypeParam, Parser::Source::Range]
          # @rbs return: void
          def correct_type_params(corrector, method_type, unused, single_uses)
            list_location = method_type.location&.[](:type_params) or return
            list_range = location_to_range(list_location)
            # A type variable in the bound of another one cannot be removed.
            names = bound_names(method_type.type_params)
            removed = unused.reject { |type_param| names.include?(type_param.name) } + single_uses.keys
            return if removed.empty?

            rest = method_type.type_params - removed
            single_uses.each { |type_param, range| corrector.replace(range, replacement_source(type_param)) }
            if rest.empty?
              corrector.remove(range_with_surrounding_space(list_range, side: :right, newlines: false))
            else
              corrector.replace(list_range, "[#{rest.map { |type_param| type_param.location&.source }.join(', ')}]")
            end
          end

          #: (::RBS::AST::TypeParam type_param) -> String
          def replacement_source(type_param)
            type_param.upper_bound_type&.location&.source || 'top'
          end
        end
      end
    end
  end
end
