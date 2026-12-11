# frozen_string_literal: true

RSpec.describe RuboCop::Cop::Committee::AssertSchemaConformWithoutRequest, :config do
  it "registers an offense when using `assert_schema_conform` without a request" do
    expect_offense(<<~RUBY)
      it 'conforms to schema' do
        assert_schema_conform(200)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^ Call an HTTP request method before asserting schema conformance.
      end
    RUBY
  end

  it "registers an offense when using `assert_response_schema_confirm` without a request" do
    expect_offense(<<~RUBY)
      it 'conforms to schema' do
        assert_response_schema_confirm(200)
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Call an HTTP request method before asserting schema conformance.
      end
    RUBY
  end

  it "registers an offense when using `assert_request_schema_confirm` without a request" do
    expect_offense(<<~RUBY)
      it 'conforms to schema' do
        assert_request_schema_confirm
        ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Call an HTTP request method before asserting schema conformance.
      end
    RUBY
  end

  it "does not register an offense when a request is made in the example" do
    expect_no_offenses(<<~RUBY)
      it 'conforms to schema' do
        get '/users'
        assert_schema_conform(200)
      end
    RUBY
  end

  it "does not register an offense when a request is made in subject" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        subject { get '/users' }

        it 'conforms to schema' do
          subject
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when a request is made in a before hook" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        before do
          get '/users'
        end

        it 'conforms to schema' do
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when a request is made in a named subject" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        subject(:get_users) { get '/users' }

        it 'conforms to schema' do
          get_users
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when a request is made in a helper method" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        def get_users
          get '/users', headers: headers
        end

        it 'conforms to schema' do
          get_users
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when a request is made with rack-test `request`" do
    expect_no_offenses(<<~RUBY)
      it 'conforms to schema' do
        request '/users', method: :get
        assert_schema_conform(200)
      end
    RUBY
  end

  it "registers an offense when a request is made in a before hook of a sibling context" do
    expect_offense(<<~RUBY)
      RSpec.describe 'Users API' do
        context 'with a request' do
          before { get '/users' }
        end

        context 'without a request' do
          it 'conforms to schema' do
            assert_schema_conform(200)
            ^^^^^^^^^^^^^^^^^^^^^^^^^^ Call an HTTP request method before asserting schema conformance.
          end
        end
      end
    RUBY
  end

  it "does not register an offense when a subject is called in a before hook" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        subject { get '/users' }

        before { subject }

        it 'conforms to schema' do
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when a request is made in `let!`" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        let!(:users) { get '/users' }

        it 'conforms to schema' do
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when a request defined in `let` is called" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        let(:get_users) { get '/users' }

        it 'conforms to schema' do
          get_users
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when a request is made in an around hook" do
    expect_no_offenses(<<~RUBY)
      RSpec.describe 'Users API' do
        around do |example|
          get '/users'
          example.run
        end

        it 'conforms to schema' do
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense in shared examples" do
    expect_no_offenses(<<~RUBY)
      RSpec.shared_examples 'a valid response' do
        it 'conforms to schema' do
          assert_schema_conform(200)
        end
      end
    RUBY
  end

  it "does not register an offense when a request is made with Rails `process`" do
    expect_no_offenses(<<~RUBY)
      it 'conforms to schema' do
        process :get, '/users'
        assert_schema_conform(200)
      end
    RUBY
  end

  context "with `AdditionalRequestMethods`" do
    let(:cop_config) { { "AdditionalRequestMethods" => ["get_users"] } }

    it "does not register an offense when a configured method is called" do
      expect_no_offenses(<<~RUBY)
        it 'conforms to schema' do
          get_users
          assert_schema_conform(200)
        end
      RUBY
    end

    it "registers an offense when a configured method is not called" do
      expect_offense(<<~RUBY)
        it 'conforms to schema' do
          get_posts
          assert_schema_conform(200)
          ^^^^^^^^^^^^^^^^^^^^^^^^^^ Call an HTTP request method before asserting schema conformance.
        end
      RUBY
    end
  end
end
