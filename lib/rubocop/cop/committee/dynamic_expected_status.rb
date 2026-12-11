# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if the actual response status is passed as the expected status.
      #
      # Passing the actual status always matches, so the status code is not checked.
      #
      # @example
      #   # bad
      #   it 'does something' do
      #     subject
      #     assert_schema_conform(response.status)
      #   end
      #
      #   # good
      #   it 'does something' do
      #     subject
      #     assert_schema_conform(200)
      #   end
      #
      class DynamicExpectedStatus < Base
        MSG = "Pass the expected HTTP status code instead of the actual response status."
        RESTRICT_ON_SEND = %i[assert_schema_conform assert_response_schema_confirm].freeze

        # @!method response_status?(node)
        def_node_matcher :response_status?, <<~PATTERN
          (send (send nil? {:response :last_response}) :status)
        PATTERN

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          status = node.first_argument
          return unless response_status?(status)

          add_offense(status)
        end
      end
    end
  end
end
