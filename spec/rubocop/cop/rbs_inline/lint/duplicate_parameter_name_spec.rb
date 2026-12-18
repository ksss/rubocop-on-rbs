# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBSInline::Lint::DuplicateParameterName, :config do
  it 'registers an offense' do
    expect_offense(<<~RUBY)
      class Foo
        #: (Integer data, String data) -> void
                                 ^^^^ Duplicate parameter name `data`.
        def foo(a, b)
        end

        # @rbs &blk: (Integer x, String x) -> void
                                        ^ Duplicate parameter name `x`.
        def baz(&blk)
        end

        # @rbs cb: ^(Integer z, String z) -> void
                                       ^ Duplicate parameter name `z`.
        def qux(cb)
        end

        attr_reader :a #: ^(Integer y, String y) -> void
                                              ^ Duplicate parameter name `y`.
      end
    RUBY
  end

  it 'does not register an offense' do
    expect_no_offenses(<<~RUBY)
      class Foo
        #: (Integer data) { (String data) -> void } -> void
        def foo(data)
        end

        # @rbs data: Integer
        def bar(data)
        end

        #: (Integer data, ?data: Integer) -> void
        def baz(*args, **opts)
        end
      end
    RUBY
  end
end
