# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Style
        # The return value of a setter method is not used.
        # `obj.name = value` always evaluates to `value`, whatever the method returns,
        # and type checkers such as Steep give the expression the type of `value`.
        # Use `void` to say that the return value should not be used.
        # It also stops type checkers from checking the method body against an unused return type.
        #
        # `[]=` and operators ending with `=`, such as `==`, are not checked.
        #
        # @example
        #   # bad
        #   def name=: (String) -> String
        #
        #   # good
        #   def name=: (String) -> void
        #
        #   # good
        #   def name=: (String) -> untyped
        #
        class SetterReturnType < RuboCop::RBS::CopBase
          include RuboCop::Cop::RBS::Mixin::SetterReturnType
          extend AutoCorrector

          alias on_rbs_def check_def
        end
      end
    end
  end
end
