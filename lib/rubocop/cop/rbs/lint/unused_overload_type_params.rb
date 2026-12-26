# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Lint
        # Notice unused overload type parameters.
        #
        # A type parameter that appears only once, as the type of a parameter, is also useless,
        # because it does not relate the parameter to any other type.
        # The autocorrection replaces it with its upper bound, or `untyped` if it has no upper bound.
        #
        # @example
        #   # bad
        #   def foo: [T] () -> void
        #
        #   # bad
        #   def foo: [T] (T) -> void
        #
        #   # bad
        #   def foo: [T < _ToInt] (T) -> void
        #
        #   # good
        #   def foo: [T] (T) -> T
        #
        #   # good
        #   def foo: (untyped) -> void
        #
        #   # good
        #   def foo: (_ToInt) -> void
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
