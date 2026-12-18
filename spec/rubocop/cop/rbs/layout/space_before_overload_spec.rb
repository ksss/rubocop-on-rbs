# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBS::Layout::SpaceBeforeOverload, :config do
  it 'registers an offense with no space around colon' do
    expect_offense(<<~RBS)
      class Foo
        def foo:() -> ::Time
               ^ Use one space before overload.
               |  () -> ::Time
               ^ Use one space before overload.

        def bar:() -> ::Time
               ^ Use one space before overload.
               |  () -> ::Time
               ^ Use one space before overload.

        def baz:[T] (T) -> T
               ^ Use one space before overload.

        def qux: () -> void
               | [T] (T) -> T

        def overload:...
                    ^ Use one space before overload.

        def overload2: () -> void
                     |  ...
                     ^ Use one space before overload.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo
        def foo: () -> ::Time
               | () -> ::Time

        def bar: () -> ::Time
               | () -> ::Time

        def baz: [T] (T) -> T

        def qux: () -> void
               | [T] (T) -> T

        def overload: ...

        def overload2: () -> void
                     | ...
      end
    RBS
  end

  it 'registers an offense after non-ASCII characters' do
    expect_offense(<<~RBS)
      # こんにちは
      class Foo
        # é
        def foo:() -> "✓"
               ^ Use one space before overload.
               |  () -> "✓"
               ^ Use one space before overload.
        def bar:  %a{x} () -> void
               ^ Use one space before overload.
      end
    RBS

    expect_correction(<<~RBS)
      # こんにちは
      class Foo
        # é
        def foo: () -> "✓"
               | () -> "✓"
        def bar: %a{x} () -> void
      end
    RBS
  end

  it 'ignores separator characters inside annotations and comments' do
    expect_no_offenses(<<~RBS)
      class Foo
        def foo: %a{x:y} () -> void
               | %a{x|y} () -> void
        def bar: # x:y
          () -> void
      end
    RBS
  end
end
