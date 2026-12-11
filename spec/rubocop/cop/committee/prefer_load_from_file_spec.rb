# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::PreferLoadFromFile, :config do
  it "registers an offense and autocorrects when using `load_from_yaml`" do
    expect_offense(<<~RUBY)
      Committee::Drivers.load_from_yaml("docs/openapi.yaml")
                         ^^^^^^^^^^^^^^ Use `Committee::Drivers.load_from_file` to cache the parsed schema across examples.
    RUBY

    expect_correction(<<~RUBY)
      Committee::Drivers.load_from_file("docs/openapi.yaml")
    RUBY
  end

  it "registers an offense and autocorrects when using `load_from_json` with `parser_options`" do
    expect_offense(<<~RUBY)
      ::Committee::Drivers.load_from_json("docs/openapi.json", parser_options: { strict_reference_validation: true })
                           ^^^^^^^^^^^^^^ Use `Committee::Drivers.load_from_file` to cache the parsed schema across examples.
    RUBY

    expect_correction(<<~RUBY)
      ::Committee::Drivers.load_from_file("docs/openapi.json", parser_options: { strict_reference_validation: true })
    RUBY
  end

  it "registers an offense without autocorrection when using `load_from_data`" do
    expect_offense(<<~RUBY)
      Committee::Drivers.load_from_data(YAML.load_file("docs/openapi.yaml"))
                         ^^^^^^^^^^^^^^ Use `Committee::Drivers.load_from_file` to cache the parsed schema across examples.
    RUBY

    expect_no_corrections
  end

  it "registers an offense without autocorrection when the path is not a string literal" do
    expect_offense(<<~RUBY)
      Committee::Drivers.load_from_yaml(schema_path)
                         ^^^^^^^^^^^^^^ Use `Committee::Drivers.load_from_file` to cache the parsed schema across examples.
    RUBY

    expect_no_corrections
  end

  it "registers an offense without autocorrection when the extension is not supported" do
    expect_offense(<<~RUBY)
      Committee::Drivers.load_from_yaml("docs/openapi.txt")
                         ^^^^^^^^^^^^^^ Use `Committee::Drivers.load_from_file` to cache the parsed schema across examples.
    RUBY

    expect_no_corrections
  end

  it "does not register an offense when using `load_from_file`" do
    expect_no_offenses(<<~RUBY)
      Committee::Drivers.load_from_file("docs/openapi.yaml")
    RUBY
  end

  it "does not register an offense when the receiver is not `Committee::Drivers`" do
    expect_no_offenses(<<~RUBY)
      MyLoader.load_from_yaml("docs/openapi.yaml")
    RUBY
  end
end
