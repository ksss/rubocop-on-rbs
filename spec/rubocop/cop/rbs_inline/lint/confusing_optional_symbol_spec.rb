# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBSInline::Lint::ConfusingOptionalSymbol, :config do
  it 'registers an offense' do
    expect_offense(<<~RUBY)
      class Foo
        # @rbs @var: :a ?
                     ^^^^ `:a ?` is confusing. Did you mean `:a?` or `:a | nil`?

        #: (:replace ?) -> void
            ^^^^^^^^^^ `:replace ?` is confusing. Did you mean `:replace?` or `:replace | nil`?
        def foo(x)
        end

        # @rbs x: :b ?
                  ^^^^ `:b ?` is confusing. Did you mean `:b?` or `:b | nil`?
        def bar(x)
        end

        attr_reader :a #: :c ?
                          ^^^^ `:c ?` is confusing. Did you mean `:c?` or `:c | nil`?

        CONST = :d #: :d ?
                      ^^^^ `:d ?` is confusing. Did you mean `:d?` or `:d | nil`?
      end
    RUBY
  end

  it 'does not register an offense' do
    expect_no_offenses(<<~RUBY)
      class Foo
        #: (:replace?) -> (:keep)?
        def foo(x)
        end
      end
    RUBY
  end
end
