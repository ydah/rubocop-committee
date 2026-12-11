# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::UnspecifiedExpectedStatus, :config do
  it "registers an offense and autocorrects when using `assert_schema_conform` " \
     "with no argument and `have_http_status`" do
    expect_offense(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status 400
        do_something
        assert_schema_conform
        ^^^^^^^^^^^^^^^^^^^^^ Specify the HTTP status code of the expected response as an argument.
      end
    RUBY

    expect_correction(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status 400
        do_something
        assert_schema_conform(400)
      end
    RUBY
  end

  it "registers an offense when using `assert_schema_conform` " \
     "with no argument" do
    expect_offense(<<~RUBY)
      it 'does something' do
        subject
        do_something
        assert_schema_conform
        ^^^^^^^^^^^^^^^^^^^^^ Specify the HTTP status code of the expected response as an argument.
      end
    RUBY

    expect_no_corrections
  end

  it "does not register an offense and autocorrects when using `assert_schema_conform` " \
     "with http status code" do
    expect_no_offenses(<<~RUBY)
      it 'does something' do
        subject
        assert_schema_conform(400)
      end
    RUBY
  end

  it "registers an offense and autocorrects when using `assert_response_schema_confirm` " \
     "with no argument" do
    expect_offense(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status 400
        do_something
        assert_response_schema_confirm
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Specify the HTTP status code of the expected response as an argument.
      end
    RUBY

    expect_correction(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status 400
        do_something
        assert_response_schema_confirm(400)
      end
    RUBY
  end

  it "does not register an offense when using `assert_response_schema_confirm` " \
     "with http status code" do
    expect_no_offenses(<<~RUBY)
      it 'does something' do
        subject
        assert_response_schema_confirm(400)
      end
    RUBY
  end

  it "autocorrects with `have_http_status` of the same request" do
    expect_offense(<<~RUBY)
      it 'creates a user' do
        get '/users'
        expect(response).to have_http_status(200)
        post '/users'
        expect(response).to have_http_status(201)
        assert_schema_conform
        ^^^^^^^^^^^^^^^^^^^^^ Specify the HTTP status code of the expected response as an argument.
      end
    RUBY

    expect_correction(<<~RUBY)
      it 'creates a user' do
        get '/users'
        expect(response).to have_http_status(200)
        post '/users'
        expect(response).to have_http_status(201)
        assert_schema_conform(201)
      end
    RUBY
  end

  it "does not autocorrect with `have_http_status` of another request" do
    expect_offense(<<~RUBY)
      it 'creates a user' do
        get '/users'
        expect(response).to have_http_status(200)
        post '/users'
        assert_schema_conform
        ^^^^^^^^^^^^^^^^^^^^^ Specify the HTTP status code of the expected response as an argument.
      end
    RUBY

    expect_no_corrections
  end
end
