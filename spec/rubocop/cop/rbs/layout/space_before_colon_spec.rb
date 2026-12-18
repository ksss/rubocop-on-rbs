# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBS::Layout::SpaceBeforeColon, :config do
  it 'registers an offense with space before colon' do
    expect_offense(<<~RBS)
      # Hello
      class Foo
        def foo : () -> ::Time
                ^ Avoid using spaces before `:`.
               | () -> ::Time

        def bar   : () -> ::Time
                  ^ Avoid using spaces before `:`.
               | () -> ::Time
      end
    RBS

    expect_correction(<<~RBS)
      # Hello
      class Foo
        def foo: () -> ::Time
               | () -> ::Time

        def bar: () -> ::Time
               | () -> ::Time
      end
    RBS
  end

  it 'registers an offense after non-ASCII characters' do
    expect_offense(<<~RBS)
      # こんにちは
      class Foo
        # é
        def foo : () -> "✓"
                ^ Avoid using spaces before `:`.
        def bar
          : %a{x} () -> void
          ^ Avoid using spaces before `:`.
      end
    RBS

    expect_correction(<<~RBS)
      # こんにちは
      class Foo
        # é
        def foo: () -> "✓"
        def bar: %a{x} () -> void
      end
    RBS
  end

  it 'ignores a colon inside a quoted method name' do
    expect_offense(<<~RBS)
      class Foo
        def `a:b` : () -> void
                  ^ Avoid using spaces before `:`.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo
        def `a:b`: () -> void
      end
    RBS
  end
end
