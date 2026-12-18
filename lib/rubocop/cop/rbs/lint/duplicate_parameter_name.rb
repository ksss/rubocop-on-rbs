# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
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
        #   def foo: (Integer data, String data) -> void
        #
        #   # good
        #   def foo: (Integer key, String value) -> void
        #
        class DuplicateParameterName < RuboCop::RBS::CopBase
          include RuboCop::Cop::RBS::Mixin::DuplicateParameterName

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
