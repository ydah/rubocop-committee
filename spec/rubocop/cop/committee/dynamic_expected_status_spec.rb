# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::DynamicExpectedStatus, :config do
  it "registers an offense when passing `response.status` to `assert_schema_conform`" do
    expect_offense(<<~RUBY)
      assert_schema_conform(response.status)
                            ^^^^^^^^^^^^^^^ Pass the expected HTTP status code instead of the actual response status.
    RUBY
  end

  it "registers an offense when passing `last_response.status` to `assert_response_schema_confirm`" do
    expect_offense(<<~RUBY)
      assert_response_schema_confirm last_response.status
                                     ^^^^^^^^^^^^^^^^^^^^ Pass the expected HTTP status code instead of the actual response status.
    RUBY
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

  it "does not register an offense when passing `status` of another object" do
    expect_no_offenses(<<~RUBY)
      assert_schema_conform(kase.status)
    RUBY
  end

  it "does not register an offense when passing `status` defined with `let`" do
    expect_no_offenses(<<~RUBY)
      assert_schema_conform(status)
    RUBY
  end
end
