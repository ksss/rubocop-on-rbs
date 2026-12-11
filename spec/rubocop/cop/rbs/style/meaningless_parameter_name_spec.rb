# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBS::Style::MeaninglessParameterName, :config do
  it 'registers an offense for every kind of method parameter' do
    expect_offense(<<~RBS)
      class Foo
        def foo: (Integer arg0, ?String arg1, *untyped arg2, key: Integer arg3, ?opt: String arg4, **untyped arg5) -> void
                          ^^^^ Stop using parameter names like `arg0`.
                                        ^^^^ Stop using parameter names like `arg1`.
                                                       ^^^^ Stop using parameter names like `arg2`.
                                                                          ^^^^ Stop using parameter names like `arg3`.
                                                                                             ^^^^ Stop using parameter names like `arg4`.
                                                                                                             ^^^^ Stop using parameter names like `arg5`.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo
        def foo: (Integer, ?String, *untyped, key: Integer, ?opt: String, **untyped) -> void
      end
    RBS
  end

  it 'registers an offense in blocks and proc types' do
    expect_offense(<<~RBS)
      class Foo
        def foo: () { (Integer arg0) -> void } -> ^(String arg1) -> void
                               ^^^^ Stop using parameter names like `arg0`.
                                                           ^^^^ Stop using parameter names like `arg1`.
        type t = ^(Integer arg10) -> void
                           ^^^^^ Stop using parameter names like `arg10`.
        attr_reader cb: ^() { (Integer arg2) -> void } -> void
                                       ^^^^ Stop using parameter names like `arg2`.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo
        def foo: () { (Integer) -> void } -> ^(String) -> void
        type t = ^(Integer) -> void
        attr_reader cb: ^() { (Integer) -> void } -> void
      end
    RBS
  end

  it 'does not register an offense for informative or missing names' do
    expect_no_offenses(<<~RBS)
      class Foo
        # arg0 in comments is fine
        def foo: (Integer, String name, Integer args0, Integer arg, Integer my_arg0) -> void
        def bar: (arg0: Integer) -> void
      end
    RBS
  end
end
