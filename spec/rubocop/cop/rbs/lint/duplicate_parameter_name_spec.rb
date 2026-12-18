# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBS::Lint::DuplicateParameterName, :config do
  it 'registers an offense for duplicated positional names' do
    expect_offense(<<~RBS)
      class Foo
        def foo: (Integer data, ?String data, *Symbol data, Float data, **untyped data) -> void
                                        ^^^^ Duplicate parameter name `data`.
                                                      ^^^^ Duplicate parameter name `data`.
                                                                  ^^^^ Duplicate parameter name `data`.
                                                                                  ^^^^ Duplicate parameter name `data`.
      end
    RBS
  end

  it 'registers an offense in blocks and procs' do
    expect_offense(<<~RBS)
      class Foo
        def foo: (^(Integer a, String a) -> void) { (Integer b, String b) -> void } -> ^(Integer c, String c) -> void
                                      ^ Duplicate parameter name `a`.
                                                                       ^ Duplicate parameter name `b`.
                                                                                                           ^ Duplicate parameter name `c`.
        attr_reader a: ^(Integer x, String x) -> void
                                           ^ Duplicate parameter name `x`.
      end
      CONST: ^(Integer x, String x) -> void
                                 ^ Duplicate parameter name `x`.
      type a = ^(Integer x) { (Integer y, String y) -> void } -> void
                                                 ^ Duplicate parameter name `y`.
    RBS
  end

  it 'does not register an offense' do
    expect_no_offenses(<<~RBS)
      class Foo
        def foo: (Integer data, String other) -> void
               | (Integer data) -> void
        def bar: (Integer data) { (String data) -> void } -> ^(Integer data) -> void
        def baz: (Integer, String, *untyped, **untyped) -> void
        def qux: (?) -> void
      end
    RBS
  end

  it 'does not register an offense for a keyword key that is the same as a positional name' do
    # e.g. a method that accepts both `get(path)` and `get(path: path)`
    expect_no_offenses(<<~RBS)
      class Foo
        def get: (String path, ?path: String) -> void
        def eval: (String script, ?Array[String] keys, ?keys: Array[String]) -> void
        def quux: (key: Integer data, value: String data) -> void
      end
    RBS
  end

  it 'does not register an offense for names starting with `_`' do
    expect_no_offenses(<<~RBS)
      class Foo
        def foo: (untyped _, untyped _) -> void
        def bar: (untyped _unused, untyped _unused) -> void
      end
    RBS
  end
end
