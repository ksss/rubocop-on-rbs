# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBSInline::Style::SetterReturnType, :config do
  it 'registers an offense' do
    expect_offense(<<~RUBY)
      class Foo
        def name=(name) #: String
                           ^^^^^^ Setter method should return `void`
          @name = name
        end

        # @rbs return: String
                       ^^^^^^ Setter method should return `void`
        def title=(title)
          @title = title
        end

        #: (String) -> String
                       ^^^^^^ Setter method should return `void`
        def self.label=(label)
          @label = label
        end
      end
    RUBY

    expect_correction(<<~RUBY)
      class Foo
        def name=(name) #: void
          @name = name
        end

        # @rbs return: void
        def title=(title)
          @title = title
        end

        #: (String) -> void
        def self.label=(label)
          @label = label
        end
      end
    RUBY
  end

  it 'removes the parentheses around the return type' do
    expect_offense(<<~RUBY)
      class Foo
        def name=(name) #: (String | Symbol)
                            ^^^^^^^^^^^^^^^ Setter method should return `void`
          @name = name
        end

        # @rbs return: (String | Symbol)
                        ^^^^^^^^^^^^^^^ Setter method should return `void`
        def title=(title)
          @title = title
        end

        #: (String) -> (String | Symbol)
                        ^^^^^^^^^^^^^^^ Setter method should return `void`
        def label=(label)
          @label = label
        end
      end
    RUBY

    expect_correction(<<~RUBY)
      class Foo
        def name=(name) #: void
          @name = name
        end

        # @rbs return: void
        def title=(title)
          @title = title
        end

        #: (String) -> void
        def label=(label)
          @label = label
        end
      end
    RUBY
  end

  it 'does not register an offense' do
    expect_no_offenses(<<~RUBY)
      class Foo
        def name=(name) #: void
          @name = name
        end

        # @rbs return: untyped
        def title=(title)
          @title = title
        end

        #: (untyped) -> bool
        def ==(other)
          true
        end

        #: (Symbol, String) -> String
        def []=(key, value)
          value
        end

        def label=(label)
          @label = label
        end
      end
    RUBY
  end
end
