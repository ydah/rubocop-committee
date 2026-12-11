# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::ExpectedStatusType, :config do
  it "registers an offense and autocorrects when passing a symbol" do
    expect_offense(<<~RUBY)
      assert_schema_conform(:ok)
                            ^^^ Pass the expected HTTP status code as an integer.
    RUBY

    expect_correction(<<~RUBY)
      assert_schema_conform(200)
    RUBY
  end

  it "registers an offense and autocorrects when passing a string" do
    expect_offense(<<~RUBY)
      assert_response_schema_confirm("404")
                                     ^^^^^ Pass the expected HTTP status code as an integer.
    RUBY

    expect_correction(<<~RUBY)
      assert_response_schema_confirm(404)
    RUBY
  end

  it "registers an offense without autocorrection when passing an unknown symbol" do
    expect_offense(<<~RUBY)
      assert_schema_conform(:unknown_status)
                            ^^^^^^^^^^^^^^^ Pass the expected HTTP status code as an integer.
    RUBY

    expect_no_corrections
  end

  it "does not register an offense when passing an integer" do
    expect_no_offenses(<<~RUBY)
      assert_schema_conform(200)
    RUBY
  end

  it "does not register an offense when passing no argument" do
    expect_no_offenses(<<~RUBY)
      assert_schema_conform
    RUBY
  end
end
