# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::OptionIgnoredWithSchema, :config do
  it "registers an offense when `strict_reference_validation` is given with `schema`" do
    expect_offense(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema: schema, strict_reference_validation: true
                                                                    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ `strict_reference_validation` is ignored when `schema` is given.
    RUBY
  end

  it "registers an offense when `schema_path` is given with `schema` in `committee_options`" do
    expect_offense(<<~RUBY)
      def committee_options
        @committee_options ||= { schema: schema, schema_path: "docs/openapi.yaml" }
                                                 ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ `schema_path` is ignored when `schema` is given.
      end
    RUBY
  end

  it "registers an offense in `let(:committee_options)`" do
    expect_offense(<<~RUBY)
      let(:committee_options) { { schema: schema, strict_reference_validation: true } }
                                                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ `strict_reference_validation` is ignored when `schema` is given.
    RUBY
  end

  it "does not register an offense when using `schema_path` with `strict_reference_validation`" do
    expect_no_offenses(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", strict_reference_validation: true
    RUBY
  end

  it "does not register an offense when `parser_options` is passed to the loader" do
    expect_no_offenses(<<~RUBY)
      use Committee::Middleware::RequestValidation,
          schema: Committee::Drivers.load_from_file("docs/openapi.yaml", parser_options: { strict_reference_validation: true })
    RUBY
  end
end
