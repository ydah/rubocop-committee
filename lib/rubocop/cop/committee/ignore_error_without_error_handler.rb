# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if `ignore_error` is enabled without `error_handler`.
      #
      # Without `error_handler`, validation errors are discarded without any record.
      # `ignore_error` also has no effect when `raise` is enabled.
      #
      # @example
      #   # bad
      #   use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", ignore_error: true
      #
      #   # bad
      #   use Committee::Middleware::RequestValidation,
      #       schema_path: "docs/openapi.yaml", ignore_error: true, raise: true
      #
      #   # good
      #   use Committee::Middleware::RequestValidation,
      #       schema_path: "docs/openapi.yaml", ignore_error: true, error_handler: ->(e, env) { Rails.logger.warn(e) }
      #
      class IgnoreErrorWithoutErrorHandler < Base
        MSG = "Set `error_handler` when enabling `ignore_error`."
        MSG_RAISE = "`ignore_error` has no effect when `raise` is enabled."

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          options = RuboCop::Committee::OptionsHash.middleware(node)
          return unless options

          ignore_error = enabled_pair(options, :ignore_error)
          return unless ignore_error

          if enabled_pair(options, :raise)
            add_offense(ignore_error, message: MSG_RAISE)
          elsif !RuboCop::Committee::OptionsHash.find_pair(options, :error_handler)
            add_offense(ignore_error)
          end
        end

        private

        def enabled_pair(options, name)
          pair = RuboCop::Committee::OptionsHash.find_pair(options, name)
          pair if pair&.value&.true_type?
        end
      end
    end
  end
end
