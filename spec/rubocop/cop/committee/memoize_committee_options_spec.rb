# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::MemoizeCommitteeOptions, :config do
  it "registers an offense and autocorrects when returning a hash literal" do
    expect_offense(<<~RUBY)
      def committee_options
        { schema_path: "docs/openapi.yaml" }
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Memoize `committee_options` with `@committee_options ||=`.
      end
    RUBY

    expect_correction(<<~RUBY)
      def committee_options
        @committee_options ||= { schema_path: "docs/openapi.yaml" }
      end
    RUBY
  end

  it "registers an offense without autocorrection when the hash follows other statements" do
    expect_offense(<<~RUBY)
      def committee_options
        schema = Committee::Drivers.load_from_file("docs/openapi.yaml")
        { schema: schema }
        ^^^^^^^^^^^^^^^^^^ Memoize `committee_options` with `@committee_options ||=`.
      end
    RUBY

    expect_no_corrections
  end

  it "does not register an offense when memoized" do
    expect_no_offenses(<<~RUBY)
      def committee_options
        @committee_options ||= { schema_path: "docs/openapi.yaml" }
      end
    RUBY
  end

  it "does not register an offense when returning a constant" do
    expect_no_offenses(<<~RUBY)
      def committee_options
        COMMITTEE_OPTIONS
      end
    RUBY
  end

  it "does not register an offense for other methods" do
    expect_no_offenses(<<~RUBY)
      def other_options
        { schema_path: "docs/openapi.yaml" }
      end
    RUBY
  end
end
