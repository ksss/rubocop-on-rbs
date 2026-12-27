# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Lint
        # Notice unused overload type parameters.
        #
        # A type parameter that appears only once, as the type of a parameter, is also useless,
        # because it does not relate the parameter to any other type.
        # The autocorrection removes unused type parameters, and replaces the ones used only once
        # with their upper bound, or `top` if they have no upper bound.
        #
        # It does not change what the type means, but it is unsafe because the type parameter
        # may be a sign of a mistake. For example, `[T] (T) -> void` may be a typo of `[T] (T) -> T`.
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
