# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::DeprecatedOption, :config do
  let(:cop_config) { { "RequireStrictReferenceValidation" => require_strict_reference_validation } }
  let(:require_strict_reference_validation) { false }

  it "registers an offense when `old_assert_behavior: true` is set" do
    expect_offense(<<~RUBY)
      def committee_options
        @committee_options ||= { schema_path: "schema.yaml", old_assert_behavior: true }
                                                             ^^^^^^^^^^^^^^^^^^^^^^^^^ Do not enable deprecated `old_assert_behavior`.
      end
    RUBY
  end

  it "registers an offense when `old_assert_behavior: true` is set in `let`" do
    expect_offense(<<~RUBY)
      let(:committee_options) { { schema_path: "schema.yaml", old_assert_behavior: true } }
                                                              ^^^^^^^^^^^^^^^^^^^^^^^^^ Do not enable deprecated `old_assert_behavior`.
    RUBY
  end

  it "does not register an offense when `old_assert_behavior` is false" do
    expect_no_offenses(<<~RUBY)
      def committee_options
        { schema_path: "schema.yaml", old_assert_behavior: false }
      end
    RUBY
  end

  it "registers an offense and autocorrects `parameter_overwite_by_rails_rule` in middleware options" do
    expect_offense(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema_path: "schema.yaml", parameter_overwite_by_rails_rule: false
                                                                                ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ `parameter_overwite_by_rails_rule` is deprecated. Use `parameter_overwrite_by_rails_rule` instead.
    RUBY

    expect_correction(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema_path: "schema.yaml", parameter_overwrite_by_rails_rule: false
    RUBY
  end

  it "registers an offense and autocorrects `parameter_overwite_by_rails_rule` in `committee_options`" do
    expect_offense(<<~RUBY)
      def committee_options
        @committee_options ||= { schema_path: "schema.yaml", "parameter_overwite_by_rails_rule": false }
                                                             ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ `parameter_overwite_by_rails_rule` is deprecated. Use `parameter_overwrite_by_rails_rule` instead.
      end
    RUBY

    expect_correction(<<~RUBY)
      def committee_options
        @committee_options ||= { schema_path: "schema.yaml", "parameter_overwrite_by_rails_rule": false }
      end
    RUBY
  end

  it "does not register an offense when `strict_reference_validation` is not set" do
    expect_no_offenses(<<~RUBY)
      use Committee::Middleware::RequestValidation, schema_path: "schema.yaml"
      Committee::Drivers.load_from_file("schema.yaml")
    RUBY
  end

  context "when `RequireStrictReferenceValidation: true`" do
    let(:require_strict_reference_validation) { true }

    it "registers an offense when `schema_path` is given without `strict_reference_validation`" do
      expect_offense(<<~RUBY)
        use Committee::Middleware::RequestValidation, schema_path: "schema.yaml"
                                                      ^^^^^^^^^^^^^^^^^^^^^^^^^^ Set `strict_reference_validation` explicitly. Its default changes to `true` in committee 6.0.
      RUBY
    end

    it "registers an offense when loading a schema without `strict_reference_validation`" do
      expect_offense(<<~RUBY)
        Committee::Drivers.load_from_file("schema.yaml")
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Set `strict_reference_validation` explicitly. Its default changes to `true` in committee 6.0.
      RUBY
    end

    it "does not register an offense when `strict_reference_validation` is set" do
      expect_no_offenses(<<~RUBY)
        use Committee::Middleware::RequestValidation, schema_path: "schema.yaml", strict_reference_validation: false
        Committee::Drivers.load_from_file("schema.yaml", parser_options: { strict_reference_validation: true })
      RUBY
    end
  end
end
