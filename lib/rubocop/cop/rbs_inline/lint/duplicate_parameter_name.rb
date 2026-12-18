# frozen_string_literal: true

module RuboCop
  module Cop
    module RBSInline
      module Lint
        # Checks for parameters with the same name in a function type.
        #
        # RBS accepts duplicated positional parameter names, but it is
        # likely a typo of another name.
        # Keyword keys are not compared, because `(String path, ?path: String)`
        # is a common way to accept a value either positionally or by keyword.
        # Names starting with `_` are allowed to be duplicated, as in Ruby.
        # Rename it to the name you meant.
        #
        # @example default
        #   # bad
        #   #: (Integer data, String data) -> void
        #   def foo(a, b)
        #   end
        #
        #   # good
        #   #: (Integer key, String value) -> void
        #   def foo(key, value)
        #   end
        #
        class DuplicateParameterName < RuboCop::RBSInline::CopBase
          include RuboCop::Cop::RBS::Mixin::DuplicateParameterName

          alias on_inline_def check_def
          alias on_inline_constant check_member
          alias on_inline_attribute check_member
          alias on_inline_var check_member
        end
      end
    end
  end
end
