# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::IgnoreErrorWithoutErrorHandler, :config do
  it "registers an offense when `ignore_error` is enabled without `error_handler`" do
    expect_offense(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", ignore_error: true
                                                                                      ^^^^^^^^^^^^^^^^^^ Set `error_handler` when enabling `ignore_error`.
    RUBY
  end

  it "registers an offense when `ignore_error` is enabled with `raise`" do
    expect_offense(<<~RUBY)
      use Committee::Middleware::ResponseValidation, schema_path: "docs/openapi.yaml", ignore_error: true, raise: true, error_handler: handler
                                                                                       ^^^^^^^^^^^^^^^^^^ `ignore_error` has no effect when `raise` is enabled.
    RUBY
  end

  it "does not register an offense when `error_handler` is given" do
    expect_no_offenses(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", ignore_error: true, error_handler: handler
    RUBY
  end

  it "does not register an offense when `ignore_error` is disabled" do
    expect_no_offenses(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", ignore_error: false
    RUBY
  end
end
