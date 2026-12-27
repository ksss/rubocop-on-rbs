# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Lint
        # Notice unused overload type parameters.
        #
        # A type parameter that appears only once, as the type of a parameter, is also useless,
        # because it does not relate the parameter to any other type.
        # The autocorrection replaces it with its upper bound, or `top` if it has no upper bound.
        #
        # @example
        #   # bad
        #   def foo: [T] () -> void
        #   def bar: [T] (T) -> void
        #   def baz: [T < _ToInt] (T) -> void
        #
        #   # good
        #   def foo: () -> void
        #   def bar: (top) -> void
        #   def baz: (_ToInt) -> void
        #
        #   # good
        #   def qux: [T] (T) -> T
        #
        class UnusedOverloadTypeParams < RuboCop::RBS::CopBase
          include RuboCop::Cop::RBS::Mixin::UnusedOverloadTypeParams
          extend AutoCorrector

          alias on_rbs_def check_def
        end
      end
    end
  end
end
