# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::SchemaCoverageLifecycle, :config do
  it "registers an offense when created in `before`" do
    expect_offense(<<~RUBY)
      before do
        @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
                           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Create `Committee::Test::SchemaCoverage` in `before(:all)` to share it across examples.
      end
    RUBY
  end

  it "registers an offense when created in `before(:each)`" do
    expect_offense(<<~RUBY)
      before(:each) do
        @schema_coverage = ::Committee::Test::SchemaCoverage.new(schema)
                           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Create `Committee::Test::SchemaCoverage` in `before(:all)` to share it across examples.
      end
    RUBY
  end

  it "does not register an offense when created in `before(:all)`" do
    expect_no_offenses(<<~RUBY)
      before(:all) do
        @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
      end
    RUBY
  end

  it "does not register an offense when created in `before(:context)`" do
    expect_no_offenses(<<~RUBY)
      before(:context) do
        @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
      end
    RUBY
  end
end
