# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBS::Lint::ConfusingOptionalSymbol, :config do
  it 'registers an offense' do
    expect_offense(<<~RBS)
      class Foo
        def foo: (:replace ?) -> :keep ?
                  ^^^^^^^^^^ `:replace ?` is confusing. Did you mean `:replace?` or `:replace | nil`?
                                 ^^^^^^^ `:keep ?` is confusing. Did you mean `:keep?` or `:keep | nil`?
        attr_reader a: :a ?
                       ^^^^ `:a ?` is confusing. Did you mean `:a?` or `:a | nil`?
        @a: :b ?
            ^^^^ `:b ?` is confusing. Did you mean `:b?` or `:b | nil`?
      end
      CONST: Array[:a ?]
                   ^^^^ `:a ?` is confusing. Did you mean `:a?` or `:a | nil`?
      $global: :g ?
               ^^^^ `:g ?` is confusing. Did you mean `:g?` or `:g | nil`?
      type a = Integer | :a ?
                         ^^^^ `:a ?` is confusing. Did you mean `:a?` or `:a | nil`?
    RBS
  end

  it 'does not register an offense' do
    expect_no_offenses(<<~RBS)
      class Foo
        def foo: (:replace?) -> (:keep)?
        def bar: (:replace | nil) -> ((:a | :b))?
      end
      type a = 1?
      type b = :foo! ?
      type c = :"a b" ?
      type d = :foo= ?
      type e = "str" ?
      type f = Integer?
    RBS
  end
end
