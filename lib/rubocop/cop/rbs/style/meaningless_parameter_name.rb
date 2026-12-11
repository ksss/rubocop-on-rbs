# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Style
        # Parameter names like `arg0` or `arg1` are not informative enough.
        # Find a good name from documents or arglists.
        # If you cannot find one, just delete the name of the parameter.
        #
        # The autocorrection deletes the name.
        #
        # @example
        #   # bad
        #   def send: (interned arg0, *untyped arg1) -> untyped
        #
        #   # good
        #   def send: (interned name, *untyped args) -> untyped
        #
        #   # good
        #   def send: (interned, *untyped) -> untyped
        #
        class MeaninglessParameterName < RuboCop::RBS::CopBase
          extend AutoCorrector

          MSG = 'Stop using parameter names like `%<name>s`.'
          PATTERN = /\Aarg\d+\z/

          #: (::RBS::AST::Members::MethodDefinition decl) -> void
          def on_rbs_def(decl)
            decl.overloads.each do |overload|
              method_type = overload.method_type
              check_function(method_type.type)
              check_function(method_type.block&.type)
              method_type.each_type do |type|
                check_type(type)
              end
            end
          end

          #: (untyped member) -> void
          def check_member(member)
            check_type(member.type)
          end

          alias on_rbs_constant check_member
          alias on_rbs_global check_member
          alias on_rbs_type_alias check_member
          alias on_rbs_attribute check_member
          alias on_rbs_var check_member

          private

          #: (::RBS::Types::t type) -> void
          def check_type(type)
            if type.is_a?(::RBS::Types::Proc)
              check_function(type.type)
              check_function(type.block&.type)
            end
            type.each_type do |t|
              check_type(t)
            end
          end

          #: (::RBS::Types::function? function) -> void
          def check_function(function)
            return unless function.is_a?(::RBS::Types::Function)

            function.each_param do |param|
              check_param(param)
            end
          end

          #: (::RBS::Types::Function::Param param) -> void
          def check_param(param)
            name = param.name or return
            return unless PATTERN.match?(name.to_s)

            name_location = param.location&.[](:name) or return
            type_location = param.type.location or return

            add_offense(location_to_range(name_location), message: format(MSG, name: name)) do |corrector|
              # Remove the name together with the whitespace between the type and the name.
              corrector.remove(range_between(type_location.end_pos, name_location.end_pos))
            end
          end
        end
      end
    end
  end
end
