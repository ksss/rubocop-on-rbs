# frozen_string_literal: true

module RuboCop
  module Cop
    module RBSInline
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
        #   def name=(name) #: String
        #     @name = name
        #   end
        #
        #   # bad
        #   # @rbs return: String
        #   def name=(name)
        #     @name = name
        #   end
        #
        #   # good
        #   def name=(name) #: void
        #     @name = name
        #   end
        #
        #   # good
        #   # @rbs return: untyped
        #   def name=(name)
        #     @name = name
        #   end
        #
        class SetterReturnType < RuboCop::RBSInline::CopBase
          include RuboCop::Cop::RBS::Mixin::SetterReturnType
          extend AutoCorrector

          alias on_inline_def check_def
        end
      end
    end
  end
end
