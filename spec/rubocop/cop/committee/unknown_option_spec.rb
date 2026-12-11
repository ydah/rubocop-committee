# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::UnknownOption, :config do
  context "with middleware options" do
    it "registers an offense with a suggestion for `raise_error`" do
      expect_offense(<<~RUBY)
        use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", raise_error: true
                                                                                        ^^^^^^^^^^^ `raise_error` is not a known committee option. Did you mean `raise`?
      RUBY
    end

    it "registers an offense with a similar name for a typo" do
      expect_offense(<<~RUBY)
        config.middleware.use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", coerce_date_time: true
                                                                                                          ^^^^^^^^^^^^^^^^ `coerce_date_time` is not a known committee option. Did you mean `coerce_date_times`?
      RUBY
    end

    it "registers an offense for a string key" do
      expect_offense(<<~RUBY)
        use Committee::Middleware::RequestValidation, "schema_path" => "docs/openapi.yaml", "raise" => true
                                                      ^^^^^^^^^^^^^ Use a symbol key. Committee does not read string keys.
                                                                                            ^^^^^^^ Use a symbol key. Committee does not read string keys.
      RUBY
    end

    it "registers an offense for a parser option" do
      expect_offense(<<~RUBY)
        use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", strict_specification_version: true
                                                                                        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Pass `strict_specification_version` via `parser_options` of `Committee::Drivers.load_from_file`.
      RUBY
    end

    it "does not register an offense for known options" do
      expect_no_offenses(<<~RUBY)
        use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", raise: true, strict: true, **options
        use Committee::Middleware::ResponseValidation, schema_path: "docs/openapi.yaml", validate_success_only: true
      RUBY
    end

    it "registers an offense for a middleware added with `insert_before` or `insert_after`" do
      expect_offense(<<~RUBY)
        config.middleware.insert_before 0, Committee::Middleware::RequestValidation, raise_error: true
                                                                                     ^^^^^^^^^^^ `raise_error` is not a known committee option. Did you mean `raise`?
        config.middleware.insert_after Rack::Head, Committee::Middleware::RequestValidation, raise_error: true
                                                                                             ^^^^^^^^^^^ `raise_error` is not a known committee option. Did you mean `raise`?
      RUBY
    end

    it "does not register an offense for other middlewares" do
      expect_no_offenses(<<~RUBY)
        use Rack::Attack, raise_error: true
      RUBY
    end
  end

  context "with test options" do
    it "registers an offense for middleware-only options in `committee_options`" do
      expect_offense(<<~RUBY)
        def committee_options
          @committee_options ||= { schema_path: "docs/openapi.yaml", raise: true, ignore_error: true }
                                                                     ^^^^^ `raise` is not used by committee test helpers.
                                                                                  ^^^^^^^^^^^^ `ignore_error` is not used by committee test helpers.
        end
      RUBY
    end

    it "registers an offense for unknown options in `let(:committee_options)`" do
      expect_offense(<<~RUBY)
        let(:committee_options) { { schema_path: "docs/openapi.yaml", "old_assert_behavior" => true, prefx: "/v1" } }
                                                                      ^^^^^^^^^^^^^^^^^^^^^ Use a symbol key. Committee does not read string keys.
                                                                                                     ^^^^^ `prefx` is not a known committee option. Did you mean `prefix`?
      RUBY
    end

    it "does not register an offense for known test options" do
      expect_no_offenses(<<~RUBY)
        def committee_options
          @committee_options ||= {
            schema: Committee::Drivers.load_from_file("docs/openapi.yaml", parser_options: { strict_specification_version: true }),
            prefix: "/v1",
            old_assert_behavior: false,
            schema_coverage: coverage
          }
        end
      RUBY
    end

    it "does not register an offense for other methods" do
      expect_no_offenses(<<~RUBY)
        def other_options
          { raise_error: true }
        end
      RUBY
    end
  end
end
