# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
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
        #   def foo: (:replace ?) -> void
        #
        #   # good
        #   def foo: (:replace | nil) -> void
        #
        #   # good
        #   def foo: ((:replace)?) -> void
        #
        class ConfusingOptionalSymbol < RuboCop::RBS::CopBase
          include RuboCop::Cop::RBS::Mixin::ConfusingOptionalSymbol

          alias on_rbs_def check_def
          alias on_rbs_constant check_member
          alias on_rbs_global check_member
          alias on_rbs_type_alias check_member
          alias on_rbs_attribute check_member
          alias on_rbs_var check_member
        end
      end
    end
  end
end
