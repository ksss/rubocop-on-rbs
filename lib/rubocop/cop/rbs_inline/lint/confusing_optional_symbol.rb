# frozen_string_literal: true

module RuboCop
  module Cop
    module RBSInline
      module Lint
        # Checks for an optional symbol literal type without parentheses.
        #
        # `:sym ?` is an optional type of `:sym`, but it is hard to tell whether
        # it is intended or a typo of the symbol `:sym?`.
        # Check which one you meant. If you meant the symbol, remove the space.
        # If you meant the optional type, write it unambiguously.
        #
        # @example default
        #   # bad
        #   #: (:replace ?) -> void
        #   def foo(x)
        #   end
        #
        #   # good
        #   #: (:replace | nil) -> void
        #   def foo(x)
        #   end
        #
        #   # good
        #   #: ((:replace)?) -> void
        #   def foo(x)
        #   end
        #
        class ConfusingOptionalSymbol < RuboCop::RBSInline::CopBase
          include RuboCop::Cop::RBS::Mixin::ConfusingOptionalSymbol

          alias on_inline_def check_def
          alias on_inline_constant check_member
          alias on_inline_attribute check_member
          alias on_inline_var check_member
        end
      end
    end
  end
end
