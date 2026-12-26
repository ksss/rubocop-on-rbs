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

              check_single_use(overload.method_type)

              type_params = overload.method_type.type_params.dup
              map = type_params.to_h { |param| [param.name, param] }
              type_params.each do |type_param|
                if type_param.upper_bound
                  used_variable_in_type(type_param.upper_bound) do |var|
                    map.delete(var.name)
                  end
                end
              end
              overload.method_type.each_type do |type|
                used_variable_in_type(type) do |var|
                  map.delete(var.name)
                end
              end
              next if map.empty?

              map.each do |name, type_param|
                next unless type_param.location

                t = location_to_range(type_param.location[:name])
                add_offense(t, message: format(MSG, variable: name))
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
          #: (::RBS::MethodType method_type) -> void
          def check_single_use(method_type)
            bound_names = bound_variable_names(method_type.type_params)
            used_names = method_type.each_type.flat_map { |type| variable_names(type) }
            replacements = {} #: Hash[::RBS::AST::TypeParam, Parser::Source::Range]
            method_type.type_params.each do |type_param|
              next if type_param.lower_bound_type
              next if bound_names.include?(type_param.name)
              next unless used_names.count(type_param.name) == 1
              next if refers_type_params?(type_param, method_type)

              location = find_param_variable_location(method_type, type_param.name) or next
              replacements[type_param] = location_to_range(location)
            end

            replacements.each_key do |type_param|
              location = type_param.location or next
              range = location_to_range(location[:name])
              message = format(MSG_SINGLE_USE, variable: type_param.name, replacement: replacement_source(type_param))
              add_offense(range, message:) do |corrector|
                # Correct the whole overload at once, because the offenses share the type parameter list.
                correct_single_use(corrector, method_type, replacements)
              end
            end
          end

          # @rbs corrector: RuboCop::Cop::Corrector
          # @rbs method_type: ::RBS::MethodType
          # @rbs replacements: Hash[::RBS::AST::TypeParam, Parser::Source::Range]
          # @rbs return: void
          def correct_single_use(corrector, method_type, replacements)
            method_type_location = method_type.location or return
            list_location = method_type_location[:type_params] or return

            replacements.each do |type_param, variable_range|
              corrector.replace(variable_range, replacement_source(type_param))
            end

            list_range = location_to_range(list_location)
            rest = method_type.type_params.reject { |type_param| replacements.key?(type_param) }
            if rest.empty?
              corrector.remove(range_with_surrounding_space(list_range, side: :right, newlines: false))
            else
              corrector.replace(list_range, "[#{rest.map { |type_param| type_param.location&.source }.join(', ')}]")
            end
          end

          #: (::RBS::AST::TypeParam type_param) -> String
          def replacement_source(type_param)
            type_param.upper_bound_type&.location&.source || 'untyped'
          end

          #: (::RBS::MethodType method_type, Symbol name) -> ::RBS::Location[untyped, untyped]?
          def find_param_variable_location(method_type, name)
            method_type.type.each_param do |param|
              type = param.type
              return type.location if type.is_a?(::RBS::Types::Variable) && type.name == name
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
