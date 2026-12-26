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
              method_type = overload.method_type
              next if method_type.type_params.empty?

              bound_names = bound_variable_names(method_type.type_params)
              used_names = method_type.each_type.flat_map { |type| variable_names(type) }

              check_unused(method_type, bound_names + used_names)
              check_single_use(method_type, bound_names, used_names)
            end
          end

          private

          #: (::RBS::MethodType method_type, Array[Symbol] names) -> void
          def check_unused(method_type, names)
            method_type.type_params.each do |type_param|
              next if names.include?(type_param.name)
              next unless type_param.location

              range = location_to_range(type_param.location[:name])
              add_offense(range, message: format(MSG, variable: type_param.name))
            end
          end

          # A type variable relates types to each other.
          # When it appears only as the type of one parameter, it relates nothing.
          #: (::RBS::MethodType method_type, Array[Symbol] bound_names, Array[Symbol] used_names) -> void
          def check_single_use(method_type, bound_names, used_names)
            replacements = {} #: Hash[::RBS::AST::TypeParam, ::RBS::Types::Variable]
            method_type.type_params.each do |type_param|
              next unless type_param.location
              next if type_param.lower_bound_type
              next if bound_names.include?(type_param.name)
              next unless used_names.count(type_param.name) == 1
              next if refers_type_params?(type_param, method_type)

              variable = find_param_variable(method_type, type_param.name) or next
              replacements[type_param] = variable
            end

            replacements.each_key do |type_param|
              range = location_to_range(type_param.location[:name])
              message = format(MSG_SINGLE_USE, variable: type_param.name, replacement: replacement_source(type_param))
              add_offense(range, message:) do |corrector|
                # Correct the whole overload at once, because the offenses share the type parameter list.
                correct_single_use(corrector, method_type, replacements)
              end
            end
          end

          # @rbs corrector: RuboCop::Cop::Corrector
          # @rbs method_type: ::RBS::MethodType
          # @rbs replacements: Hash[::RBS::AST::TypeParam, ::RBS::Types::Variable]
          # @rbs return: void
          def correct_single_use(corrector, method_type, replacements)
            replacements.each do |type_param, variable|
              corrector.replace(location_to_range(variable.location), replacement_source(type_param))
            end

            list_range = location_to_range(method_type.location[:type_params])
            rest = method_type.type_params.reject { |type_param| replacements.key?(type_param) }
            if rest.empty?
              corrector.remove(range_with_surrounding_space(list_range, side: :right, newlines: false))
            else
              corrector.replace(list_range, "[#{rest.map { |type_param| type_param.location.source }.join(', ')}]")
            end
          end

          #: (::RBS::AST::TypeParam type_param) -> String
          def replacement_source(type_param)
            type_param.upper_bound_type&.location&.source || 'untyped'
          end

          #: (::RBS::MethodType method_type, Symbol name) -> ::RBS::Types::Variable?
          def find_param_variable(method_type, name)
            method_type.type.each_param do |param|
              type = param.type
              return type if type.is_a?(::RBS::Types::Variable) && type.name == name && type.location
            end
            nil
          end

          #: (::RBS::AST::TypeParam type_param, ::RBS::MethodType method_type) -> bool
          def refers_type_params?(type_param, method_type)
            bound_variable_names([type_param]).intersect?(method_type.type_params.map(&:name))
          end

          #: (Array[::RBS::AST::TypeParam] type_params) -> Array[Symbol]
          def bound_variable_names(type_params)
            type_params.flat_map do |type_param|
              bounds = [type_param.upper_bound_type, type_param.lower_bound_type].compact
              bounds.flat_map { |type| variable_names(type) }
            end
          end

          #: (::RBS::Types::t type) -> Array[Symbol]
          def variable_names(type)
            return [type.name] if type.is_a?(::RBS::Types::Variable)

            type.each_type.flat_map { |t| variable_names(t) }
          end
        end
      end
    end
  end
end
