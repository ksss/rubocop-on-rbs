# frozen_string_literal: true

module RuboCop
  module Cop
    module RBSInline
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
        #   #: [T] () -> void
        #   def foo
        #   end
        #
        #   #: [T] (T) -> void
        #   def bar(x)
        #   end
        #
        #   #: [T < _ToInt] (T) -> void
        #   def baz(x)
        #   end
        #
        #   # good
        #   #: () -> void
        #   def foo
        #   end
        #
        #   #: (top) -> void
        #   def bar(x)
        #   end
        #
        #   #: (_ToInt) -> void
        #   def baz(x)
        #   end
        #
        #   # good
        #   #: [T] (T) -> T
        #   def qux(x)
        #   end
        #
        class UnusedOverloadTypeParams < RuboCop::RBSInline::CopBase
          include RuboCop::Cop::RBS::Mixin::UnusedOverloadTypeParams
          extend AutoCorrector

          alias on_inline_def check_def
        end
      end
    end
  end
end
