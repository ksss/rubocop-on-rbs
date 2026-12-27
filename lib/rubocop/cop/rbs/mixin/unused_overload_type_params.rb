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
              check_single_use(overload.method_type, used_names)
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
          #: (::RBS::MethodType method_type, Array[Symbol] used_names) -> void
          def check_single_use(method_type, used_names)
            replacements = {} #: Hash[::RBS::AST::TypeParam, Parser::Source::Range]
            method_type.type.each_param do |param|
              type = param.type
              next unless type.is_a?(::RBS::Types::Variable) && used_names.count(type.name) == 1

              type_param = method_type.type_params.find { |t| t.name == type.name } or next
              next if type_param.lower_bound_type || related_by_bound?(type_param, method_type)

              location = type.location or next
              replacements[type_param] = location_to_range(location)
            end

            replacements.each_key do |type_param|
              location = type_param.location or next
              message = format(MSG_SINGLE_USE, variable: type_param.name, replacement: replacement_source(type_param))
              add_offense(location_to_range(location[:name]), message:) do |corrector|
                # Correct the whole overload at once, because the offenses share the type parameter list.
                correct_single_use(corrector, method_type, replacements)
              end
            end
          end

          # `[A < Array[B], B]` relates `A` and `B`.
          #: (::RBS::AST::TypeParam type_param, ::RBS::MethodType method_type) -> bool
          def related_by_bound?(type_param, method_type)
            method_type.type_params.any? do |other|
              names = other.equal?(type_param) ? method_type.type_param_names : [type_param.name]
              bounds = [other.upper_bound_type, other.lower_bound_type].compact
              bounds.any? { |bound| bound.free_variables.intersect?(names.to_set) }
            end
          end

          # @rbs corrector: RuboCop::Cop::Corrector
          # @rbs method_type: ::RBS::MethodType
          # @rbs replacements: Hash[::RBS::AST::TypeParam, Parser::Source::Range]
          # @rbs return: void
          def correct_single_use(corrector, method_type, replacements)
            list_location = method_type.location&.[](:type_params) or return
            list_range = location_to_range(list_location)
            rest = method_type.type_params - replacements.keys

            replacements.each { |type_param, range| corrector.replace(range, replacement_source(type_param)) }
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
