# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::ExceptParameterKey, :config do
  it "registers an offense when using an unknown key" do
    expect_offense(<<~RUBY)
      assert_request_schema_confirm(except: { header: ["authorization"], query: ["page"] })
                                              ^^^^^^ Use `:headers`, `:query` or `:body` as the key of `except`.
    RUBY
  end

  it "registers an offense when using a string key" do
    expect_offense(<<~RUBY)
      assert_request_schema_confirm(except: { "headers" => ["authorization"] })
                                              ^^^^^^^^^ Use `:headers`, `:query` or `:body` as the key of `except`.
    RUBY
  end

  it "does not register an offense when using known keys" do
    expect_no_offenses(<<~RUBY)
      assert_request_schema_confirm(except: { headers: ["authorization"], query: ["page"], body: ["name"] })
    RUBY
  end

  it "does not register an offense without `except`" do
    expect_no_offenses(<<~RUBY)
      assert_request_schema_confirm
    RUBY
  end
end
