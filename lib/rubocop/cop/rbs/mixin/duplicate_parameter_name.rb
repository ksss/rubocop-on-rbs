# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Mixin
        # Shared implementation of `RBS/Lint/DuplicateParameterName` and `RBSInline/Lint/DuplicateParameterName`.
        # @rbs module-self: RuboCop::Cop::Base
        # @rbs module-self: RuboCop::RBS::CopHelper
        module DuplicateParameterName
          MSG = 'Duplicate parameter name `%<name>s`.'

          #: (::RBS::AST::Members::MethodDefinition | ::RBS::AST::Ruby::Members::DefMember decl) -> void
          def check_def(decl)
            decl.overloads.each do |overload|
              method_type = overload.method_type
              check_function(method_type.type)
              check_block(method_type.block)
              method_type.each_type do |type|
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
            on_type([::RBS::Types::Proc], type) do |proc_type|
              next unless proc_type.is_a?(::RBS::Types::Proc)

              check_function(proc_type.type)
              check_block(proc_type.block)
            end
          end

          #: (::RBS::Types::Block? block) -> void
          def check_block(block)
            check_function(block.type) if block
          end

          # Compare only positional names, in source order.
          # A keyword key is not compared: `(String path, ?path: String)` is a common way to
          # write a method that takes a value either positionally or by keyword.
          # A name after a keyword key (`key: Integer name`) is only documentation, so it is ignored.
          # Names starting with `_` mean unused, and Ruby also allows duplicating them.
          #: (::RBS::Types::function func) -> void
          def check_function(func)
            return unless func.is_a?(::RBS::Types::Function)

            seen = {} #: Hash[Symbol, true]
            params = [*func.required_positionals, *func.optional_positionals, func.rest_positionals,
                      *func.trailing_positionals, func.rest_keywords]
            params.each do |param|
              name = param&.name or next
              next if name.start_with?('_')

              name_location = param&.location&.[](:name) or next
              if seen[name]
                add_offense(location_to_range(name_location), message: format(MSG, name: name))
              else
                seen[name] = true
              end
            end
          end
        end
      end
    end
  end
end
