# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if the expected HTTP status code is passed as an integer.
      #
      # Committee compares the expected status with the integer response status,
      # so a symbol or a string never matches.
      #
      # @example
      #   # bad
      #   assert_schema_conform(:ok)
      #   assert_schema_conform("200")
      #
      #   # good
      #   assert_schema_conform(200)
      #
      class ExpectedStatusType < Base
        extend AutoCorrector

        MSG = "Pass the expected HTTP status code as an integer."
        RESTRICT_ON_SEND = %i[assert_schema_conform assert_response_schema_confirm].freeze

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          status = node.first_argument
          return unless status&.type?(:sym, :str)

          add_offense(status) do |corrector|
            code = RuboCop::Committee::StatusCode.value(status)
            corrector.replace(status, code.to_s) if code
          end
        end
      end
    end
  end
end
