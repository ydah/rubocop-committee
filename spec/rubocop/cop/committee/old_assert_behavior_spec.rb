# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::OldAssertBehavior, :config do
  it "registers an offense when `old_assert_behavior: true` is set in `committee_options`" do
    expect_offense(<<~RUBY)
      def committee_options
        @committee_options ||= { schema_path: "schema.yaml", old_assert_behavior: true }
                                                             ^^^^^^^^^^^^^^^^^^^^^^^^^ Do not enable `old_assert_behavior`. It skips request validation in `assert_schema_conform`.
      end
    RUBY
  end

  it "registers an offense when `old_assert_behavior: true` is set in `let`" do
    expect_offense(<<~RUBY)
      let(:committee_options) { { schema_path: "schema.yaml", old_assert_behavior: true } }
                                                              ^^^^^^^^^^^^^^^^^^^^^^^^^ Do not enable `old_assert_behavior`. It skips request validation in `assert_schema_conform`.
    RUBY
  end

  it "registers an offense when `old_assert_behavior` is assigned to `@committee_options`" do
    expect_offense(<<~RUBY)
      @committee_options[:old_assert_behavior] = true
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Do not enable `old_assert_behavior`. It skips request validation in `assert_schema_conform`.
    RUBY
  end

  it "registers an offense when `old_assert_behavior` is assigned to `committee_options`" do
    expect_offense(<<~RUBY)
      committee_options[:old_assert_behavior] = true
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Do not enable `old_assert_behavior`. It skips request validation in `assert_schema_conform`.
    RUBY
  end

  it "does not register an offense when `old_assert_behavior` is false" do
    expect_no_offenses(<<~RUBY)
      def committee_options
        { schema_path: "schema.yaml", old_assert_behavior: false }
      end
      @committee_options[:old_assert_behavior] = false
    RUBY
  end
end
