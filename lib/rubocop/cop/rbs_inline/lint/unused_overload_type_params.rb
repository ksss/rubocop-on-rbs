# frozen_string_literal: true

module RuboCop
  module Cop
    module RBSInline
      module Lint
        # Notice unused overload type parameters.
        #
        # A type parameter that appears only once, as the type of a parameter, is also useless,
        # because it does not relate the parameter to any other type.
        # The autocorrection replaces it with its upper bound, or `top` if it has no upper bound.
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
