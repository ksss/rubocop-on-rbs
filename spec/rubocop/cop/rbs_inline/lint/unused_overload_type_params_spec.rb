# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBSInline::Lint::UnusedOverloadTypeParams, :config do
  it 'registers an offense' do
    expect_offense(<<~RUBY)
      class Foo
        #: [T] () -> void
            ^ Unused overload type variable - `T`.
        def foo
        end

        # @rbs [T, U] (T) -> T
                   ^ Unused overload type variable - `U`.
        def bar(x)
        end
      end
    RUBY

    expect_correction(<<~RUBY)
      class Foo
        #: () -> void
        def foo
        end

        # @rbs [T] (T) -> T
        def bar(x)
        end
      end
    RUBY
  end

  it 'registers an offense and corrects type variables used only as a parameter' do
    expect_offense(<<~RUBY)
      class Foo
        #: [T] (T) -> void
            ^ Overload type variable `T` is used only once. Use `top` instead.
        def foo(x)
        end

        # @rbs [T, U < _ToInt] (T, U) -> T
                   ^ Overload type variable `U` is used only once. Use `_ToInt` instead.
        def bar(x, y)
        end
      end
    RUBY

    expect_correction(<<~RUBY)
      class Foo
        #: (top) -> void
        def foo(x)
        end

        # @rbs [T] (T, _ToInt) -> T
        def bar(x, y)
        end
      end
    RUBY
  end

  it 'does not register an offense' do
    expect_no_offenses(<<~RUBY)
      class Foo
        #: [T] (T) -> T
        def foo(x)
        end

        #: [T, U < Array[T]] (U) -> void
        def bar(x)
        end
      end
    RUBY
  end
end
