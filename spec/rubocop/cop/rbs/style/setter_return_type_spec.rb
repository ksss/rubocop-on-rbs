# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBS::Style::SetterReturnType, :config do
  it 'registers an offense' do
    expect_offense(<<~RBS)
      class Foo
        def name=: (String) -> String
                               ^^^^^^ Setter method should return `void`
        def self.name=: (String) -> String
                                    ^^^^^^ Setter method should return `void`
        def self?.name=: (String) -> String
                                     ^^^^^^ Setter method should return `void`
        def value=: (String) -> String
                                ^^^^^^ Setter method should return `void`
                  | (Integer) -> Integer
                                 ^^^^^^^ Setter method should return `void`
      end

      interface _Named
        def name=: (String) -> String
                               ^^^^^^ Setter method should return `void`
      end
    RBS

    expect_correction(<<~RBS)
      class Foo
        def name=: (String) -> void
        def self.name=: (String) -> void
        def self?.name=: (String) -> void
        def value=: (String) -> void
                  | (Integer) -> void
      end

      interface _Named
        def name=: (String) -> void
      end
    RBS
  end

  it 'does not register an offense' do
    expect_no_offenses(<<~RBS)
      class Foo
        def name=: (String) -> void
        def value=: (String) -> untyped
        def ==: (untyped) -> bool
        def !=: (untyped) -> bool
        def <=: (untyped) -> bool
        def >=: (untyped) -> bool
        def ===: (untyped) -> bool
        def []=: (Symbol, String) -> String
        def label=: (Symbol) -> Symbol | ...
        attr_writer title: String
      end
    RBS
  end
end
