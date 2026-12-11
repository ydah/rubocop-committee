# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::RedundantResponseStatusAssertions, :config do
  it "registers an offense and autocorrects when using `assert_schema_conform` " \
     "with argument and `have_http_status`" do
    expect_offense(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status(400)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Remove redundant HTTP response status code validation.
        do_something
        assert_schema_conform(400)
      end
    RUBY

    expect_correction(<<~RUBY)
      it 'does something' do
        subject
        do_something
        assert_schema_conform(400)
      end
    RUBY
  end

  it "registers an offense and autocorrects when using `assert_response_schema_confirm` " \
     "with argument and `have_http_status`" do
    expect_offense(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status 400
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Remove redundant HTTP response status code validation.
        do_something
        assert_response_schema_confirm 400
      end
    RUBY

    expect_correction(<<~RUBY)
      it 'does something' do
        subject
        do_something
        assert_response_schema_confirm 400
      end
    RUBY
  end

  it "does not register an offense when using `assert_schema_conform` " \
     "with no argument and `have_http_status`" do
    expect_no_offenses(<<~RUBY)
      it 'does something' do
        subject
        do_something
        expect(response).to have_http_status(400)
        assert_schema_conform
      end
    RUBY
  end

  it "registers an offense and autocorrects when using `have_http_status` with a symbol" do
    expect_offense(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status(:ok)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Remove redundant HTTP response status code validation.
        assert_schema_conform(200)
      end
    RUBY

    expect_correction(<<~RUBY)
      it 'does something' do
        subject
        assert_schema_conform(200)
      end
    RUBY
  end

  it "registers an offense and autocorrects when using `have_http_status` with an obsolete Rack symbol" do
    expect_offense(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status(:unprocessable_entity)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Remove redundant HTTP response status code validation.
        assert_schema_conform(422)
      end
    RUBY

    expect_correction(<<~RUBY)
      it 'does something' do
        subject
        assert_schema_conform(422)
      end
    RUBY
  end

  it "registers an offense and autocorrects when using `eq` with `response.status`" do
    expect_offense(<<~RUBY)
      it 'does something' do
        subject
        expect(response.status).to eq 201
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Remove redundant HTTP response status code validation.
        assert_schema_conform(201)
      end
    RUBY

    expect_correction(<<~RUBY)
      it 'does something' do
        subject
        assert_schema_conform(201)
      end
    RUBY
  end

  it "registers an offense and autocorrects when using `assert_response`" do
    expect_offense(<<~RUBY)
      test 'does something' do
        get '/users'
        assert_response :not_found
        ^^^^^^^^^^^^^^^^^^^^^^^^^^ Remove redundant HTTP response status code validation.
        assert_response_schema_confirm(404)
      end
    RUBY

    expect_correction(<<~RUBY)
      test 'does something' do
        get '/users'
        assert_response_schema_confirm(404)
      end
    RUBY
  end

  it "does not register an offense when the status codes differ" do
    expect_no_offenses(<<~RUBY)
      it 'does something' do
        subject
        expect(response).to have_http_status(400)
        assert_schema_conform(200)
      end
    RUBY
  end

  it "does not register an offense when using `assert_response` with a status range" do
    expect_no_offenses(<<~RUBY)
      test 'does something' do
        get '/users'
        assert_response :success
        assert_schema_conform(200)
      end
    RUBY
  end

  it "does not register an offense for a status assertion of another request" do
    expect_no_offenses(<<~RUBY)
      it 'does something' do
        get '/users'
        expect(response).to have_http_status(200)
        get '/users/1'
        assert_schema_conform(200)
      end
    RUBY
  end
end
