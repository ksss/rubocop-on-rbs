# frozen_string_literal: true

require 'spec_helper'

RSpec.describe RuboCop::Cop::RBS::Layout::ExtraSpacing, :config do
  it 'registers an offense' do
    expect_offense(<<~RBS)
      class      Foo   <   Bar      # Comment
           ^^^^^ Unnecessary spacing detected.
                    ^^ Unnecessary spacing detected.
                        ^^ Unnecessary spacing detected.
                              ^^^^^ Unnecessary spacing detected.
        def foo: () -> void     # Comment
               | () -> void     # Comment

        def  bar  :  (  )  ->  void
           ^ Unnecessary spacing detected.
                ^ Unnecessary spacing detected.
                   ^ Unnecessary spacing detected.
                      ^ Unnecessary spacing detected.
                         ^ Unnecessary spacing detected.
                             ^ Unnecessary spacing detected.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo < Bar # Comment
        def foo: () -> void     # Comment
               | () -> void     # Comment

        def bar : ( ) -> void
      end
    RBS
  end

  it 'compares the end line of a token spanning lines with the start line of the next token' do
    expect_offense(<<~RBS)
      class Foo
        %a{foo
        bar}  def a: () -> void
            ^ Unnecessary spacing detected.
      end
    RBS

    expect_correction(<<~RBS)
      class Foo
        %a{foo
        bar} def a: () -> void
      end
    RBS
  end

  it 'treats comments as aligned by character column on lines with non-ASCII characters' do
    expect_no_offenses(<<~RBS)
      type a = "あ"  # x
      type b = "a"  # y
    RBS
  end
end
