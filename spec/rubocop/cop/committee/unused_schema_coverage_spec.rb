# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::UnusedSchemaCoverage, :config do
  it "registers an offense when schema coverage is set up but not reported" do
    expect_offense(<<~RUBY)
      RSpec.describe 'Users API' do
        before do
          @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Call `report` or `report_flatten` when schema coverage is set up.
          @committee_options[:schema_coverage] = @schema_coverage
        end

        it 'does something' do
          get '/users'
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when report is called" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        before do
          @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
          @committee_options[:schema_coverage] = @schema_coverage
        end

        after(:all) do
          @schema_coverage.report
        end
      end
    RUBY
  end

  it "does not register an offense when report_flatten is called" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        before do
          @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
          @committee_options[:schema_coverage] = @schema_coverage
        end

        after(:all) do
          @schema_coverage.report_flatten
        end
      end
    RUBY
  end

  it "does not register an offense when schema coverage is not used" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        before do
          @committee_options[:schema_path] = 'schema.yaml'
        end
      end
    RUBY
  end

  it "registers an offense when a local variable is not reported" do
    expect_offense(<<~RUBY)
      describe "schema coverage" do
        before do
          schema_coverage = Committee::Test::SchemaCoverage.new(openapi_schema)
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Call `report` or `report_flatten` when schema coverage is set up.
          @committee_options[:schema_coverage] = schema_coverage
        end
      end
    RUBY
  end

  it "does not register an offense when a local variable is reported" do
    expect_no_offenses(<<~RUBY)
      describe "schema coverage" do
        before do
          schema_coverage = Committee::Test::SchemaCoverage.new(openapi_schema)
          @committee_options[:schema_coverage] = schema_coverage
        end

        after do
          coverage_report = schema_coverage.report
        end
      end
    RUBY
  end

  it "registers an offense when an instance variable with another name is not reported" do
    expect_offense(<<~RUBY)
      describe "schema coverage" do
        before(:all) do
          @coverage = Committee::Test::SchemaCoverage.new(schema)
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Call `report` or `report_flatten` when schema coverage is set up.
        end

        after(:all) do
          @schema_coverage.report
        end
      end
    RUBY
  end

  it "does not register an offense when schema coverage is passed to a helper" do
    expect_no_offenses(<<~RUBY)
      describe "schema coverage" do
        before(:all) do
          @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
        end

        after(:all) do
          Reporter.write(@schema_coverage)
        end
      end
    RUBY
  end

  it "registers an offense when schema coverage is only passed in a hash" do
    expect_offense(<<~RUBY)
      describe "schema coverage" do
        before(:all) do
          @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Call `report` or `report_flatten` when schema coverage is set up.
        end

        def committee_options
          { schema_coverage: @schema_coverage }
        end
      end
    RUBY
  end
end
