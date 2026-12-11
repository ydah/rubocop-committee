# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check for validation of redundant response HTTP status codes.
      #
      # @example
      #   # bad
      #   it 'does something' do
      #     subject
      #     expect(response).to have_http_status 400
      #     assert_schema_conform(400)
      #   end
      #
      #   # bad
      #   it 'does something' do
      #     subject
      #     expect(response.status).to eq(200)
      #     assert_schema_conform(200)
      #   end
      #
      #   # bad
      #   test 'does something' do
      #     get '/users'
      #     assert_response :ok
      #     assert_schema_conform(200)
      #   end
      #
      #   # good
      #   it 'does something' do
      #     subject
      #     assert_schema_conform(400)
      #   end
      #
      class RedundantResponseStatusAssertions < Base
        include RangeHelp
        extend AutoCorrector

        MSG = "Remove redundant HTTP response status code validation."
        RESTRICT_ON_SEND = %i[assert_schema_conform assert_response_schema_confirm].freeze

        # @!method status_assertion(node)
        def_node_matcher :status_assertion, <<~PATTERN
          {
            (send (send nil? :expect _) :to (send nil? :have_http_status $_))
            (send (send nil? :expect (send _ :status)) :to (send nil? :eq $_))
            (send nil? :assert_response $_)
          }
        PATTERN

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          expected_status = RuboCop::Committee::StatusCode.value(node.first_argument)
          return unless expected_status

          RuboCop::Committee::RequestSegment.statements(node).each do |statement|
            status = status_assertion(statement)
            next unless status && RuboCop::Committee::StatusCode.value(status) == expected_status

            autocorrect(statement.source_range)
          end
        end

        private

        def autocorrect(bad_range)
          add_offense(bad_range) do |corrector|
            corrector.remove(range_by_whole_lines(bad_range, include_final_newline: true))
          end
        end
      end
    end
  end
end
