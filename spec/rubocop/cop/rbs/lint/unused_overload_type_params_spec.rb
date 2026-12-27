# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBS::Lint::UnusedOverloadTypeParams, :config do
  it 'registers an offense' do
    expect_offense(<<~RBS)
      class Foo
        def foo: [T] () -> void
                  ^ Unused overload type variable - `T`.
        def bar: [A, B] (A) -> A
                     ^ Unused overload type variable - `B`.
        def baz: [T < Integer, U < String] () -> T
                               ^ Unused overload type variable - `U`.
      end

      class Bar[A]
        def m: [B] () -> A
                ^ Unused overload type variable - `B`.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo
        def foo: () -> void
        def bar: [A] (A) -> A
        def baz: [T < Integer] () -> T
      end

      class Bar[A]
        def m: () -> A
      end
    RBS
  end

  it 'corrects unused type variables and type variables used only once together' do
    expect_offense(<<~RBS)
      class Foo
        def foo: [A, B, C] (A, C) -> A
                     ^ Unused overload type variable - `B`.
                        ^ Overload type variable `C` is used only once. Use `top` instead.
        def bar: [A, B] (A) -> void
                  ^ Overload type variable `A` is used only once. Use `top` instead.
                     ^ Unused overload type variable - `B`.
        def baz: [A < Array[B], B] () -> void
                  ^ Unused overload type variable - `A`.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo
        def foo: [A] (A, top) -> A
        def bar: (top) -> void
        def baz: () -> void
      end
    RBS
  end

  it 'does not remove a type variable in the bound of another one' do
    expect_offense(<<~RBS)
      class Foo
        def foo: [A < array[B], B] (A) -> A
                                ^ Unused overload type variable - `B`.
      end
    RBS

    expect_no_corrections
  end

  it 'does not register an offense' do
    expect_no_offenses(<<~RBS)
      class Foo
        def foo: [T] () -> T
        def bar: [T] (Array[T | Integer]) -> void
        def baz: [T] ({a: array[[T]]}) -> void
        def nest: [A < Array[B], B < Integer] (A) -> void
        def alias_bound: [A < array[B], B] (A, B) -> void
        def return: [T] (T) -> T
        def two_params: [T] (T, T) -> void
        def block: [T] (T) { (T) -> void } -> void
        def block_self: [T] (T) { () [self: T] -> void } -> void
        def block_param: [T] () { (T) -> void } -> void
        def lower_bound: [T > Integer] (T) -> void
      end
    RBS
  end

  it 'registers an offense and corrects type variables used only as a parameter' do
    expect_offense(<<~RBS)
      class Foo[E]
        def free: [T] (T x) -> void
                   ^ Overload type variable `T` is used only once. Use `top` instead.
        def bounded: [T < _ToInt] (T x) -> void
                      ^ Overload type variable `T` is used only once. Use `_ToInt` instead.
        def alias_bounded: [T < array[E]] (?T x) -> void
                            ^ Overload type variable `T` is used only once. Use `array[E]` instead.
        def 日本語: [T] (key: T) -> void
                  ^ Overload type variable `T` is used only once. Use `top` instead.
        def some: [A, B < _ToS, C] (A, B, *C) -> A
                      ^ Overload type variable `B` is used only once. Use `_ToS` instead.
                                ^ Overload type variable `C` is used only once. Use `top` instead.
        def all: [A, B] (A, B) -> void
                  ^ Overload type variable `A` is used only once. Use `top` instead.
                     ^ Overload type variable `B` is used only once. Use `top` instead.
        def overloads: (Encoding x) -> void
                     | [T < _ToStr] (T x) -> void
                        ^ Overload type variable `T` is used only once. Use `_ToStr` instead.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo[E]
        def free: (top x) -> void
        def bounded: (_ToInt x) -> void
        def alias_bounded: (?array[E] x) -> void
        def 日本語: (key: top) -> void
        def some: [A] (A, _ToS, *top) -> A
        def all: (top, top) -> void
        def overloads: (Encoding x) -> void
                     | (_ToStr x) -> void
      end
    RBS
  end
end
