# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::CoercionWithoutParamsKey, :config do
  it "registers an offense when coercion is enabled without `params_key`" do
    expect_offense(<<~RUBY)
      config.middleware.use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", coerce_date_times: true
                                                                                                        ^^^^^^^^^^^^^^^^^^^^^^^ Set `params_key` to reflect coerced values in Rails `params`.
    RUBY
  end

  it "registers an offense for each enabled coercion option" do
    expect_offense(<<~RUBY)
      Rails.application.config.middleware.use Committee::Middleware::RequestValidation,
                                              schema_path: "docs/openapi.yaml", coerce_query_params: true, coerce_path_params: true
                                                                                ^^^^^^^^^^^^^^^^^^^^^^^^^ Set `params_key` to reflect coerced values in Rails `params`.
                                                                                                           ^^^^^^^^^^^^^^^^^^^^^^^^ Set `params_key` to reflect coerced values in Rails `params`.
    RUBY
  end

  it "does not register an offense when `params_key` is given" do
    expect_no_offenses(<<~RUBY)
      config.middleware.use Committee::Middleware::RequestValidation,
                            schema_path: "docs/openapi.yaml", coerce_date_times: true,
                            params_key: "action_dispatch.request.request_parameters"
    RUBY
  end

  it "does not register an offense when coercion is not explicitly enabled" do
    expect_no_offenses(<<~RUBY)
      config.middleware.use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", coerce_date_times: false
    RUBY
  end

  it "does not register an offense outside Rails middleware configuration" do
    expect_no_offenses(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", coerce_date_times: true
    RUBY
  end
end
