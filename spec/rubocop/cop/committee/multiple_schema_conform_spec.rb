# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::MultipleSchemaConform, :config do
  it "registers an offense for multiple response assertions in the same request block" do
    expect_offense(<<~RUBY)
      it 'returns users' do
        get '/users'
        assert_schema_conform(200)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid validating the response multiple times in the same request block.
        assert_response_schema_confirm(200)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid validating the response multiple times in the same request block.
      end
    RUBY
  end

  it "registers offenses for duplicate assertions in the same request block" do
    expect_offense(<<~RUBY)
      it 'returns users' do
        get '/users'
        assert_schema_conform(200)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid validating the response multiple times in the same request block.
        assert_schema_conform(200)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid validating the response multiple times in the same request block.
      end
    RUBY
  end

  it "registers offenses only for response assertions when a request assertion is also present" do
    expect_offense(<<~RUBY)
      it 'returns users' do
        get '/users'
        assert_request_schema_confirm
        assert_response_schema_confirm(200)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid validating the response multiple times in the same request block.
        assert_schema_conform(200)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^ Avoid validating the response multiple times in the same request block.
      end
    RUBY
  end

  it "does not register an offense for a single assertion" do
    expect_no_offenses(<<~RUBY)
      it 'returns users' do
        get '/users'
        assert_schema_conform(200)
      end
    RUBY
  end

  it "does not register an offense for request and response assertions" do
    expect_no_offenses(<<~RUBY)
      it 'returns unauthorized' do
        get '/users'
        assert_request_schema_confirm(except: { headers: ['authorization'] })
        assert_response_schema_confirm(401)
      end
    RUBY
  end

  it "does not register an offense for request assertion with schema conform" do
    expect_no_offenses(<<~RUBY)
      it 'returns users' do
        get '/users'
        assert_request_schema_confirm
        assert_schema_conform(200)
      end
    RUBY
  end

  it "does not register an offense when assertions are in separate request blocks" do
    expect_no_offenses(<<~RUBY)
      it 'creates and retrieves user' do
        post '/users', params: { name: 'test' }
        assert_schema_conform(201)

        get '/users/1'
        assert_schema_conform(200)
      end
    RUBY
  end
end
