# frozen_string_literal: true

module RuboCop
  module Cop
    module RBSInline
      module Lint
        # Notice unused overload type parameters.
        #
        # A type parameter that appears only once, as the type of a parameter, is also useless,
        # because it does not relate the parameter to any other type.
        # The autocorrection replaces it with its upper bound, or `untyped` if it has no upper bound.
        #
        # @example
        #   # bad
        #   #: [T] () -> void
        #   def foo
        #   end
        #
        #   # bad
        #   #: [T] (T) -> void
        #   def foo(x)
        #   end
        #
        #   # good
        #   #: (untyped) -> void
        #   def foo(x)
        #   end
        #
        #   # good
        #   #: [T] (T) -> T
        #   def foo(x)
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
