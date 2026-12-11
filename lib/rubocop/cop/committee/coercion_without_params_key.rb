# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if coercion is enabled without `params_key` in a Rails application.
      #
      # Committee writes coerced values to `committee.params` by default,
      # which Rails does not read. Set `params_key` to
      # `action_dispatch.request.request_parameters` to reflect them in `params`.
      #
      # @example
      #   # bad
      #   config.middleware.use Committee::Middleware::RequestValidation,
      #                         schema_path: "docs/openapi.yaml", coerce_date_times: true
      #
      #   # good
      #   config.middleware.use Committee::Middleware::RequestValidation,
      #                         schema_path: "docs/openapi.yaml", coerce_date_times: true,
      #                         params_key: "action_dispatch.request.request_parameters"
      #
      class CoercionWithoutParamsKey < Base
        MSG = "Set `params_key` to reflect coerced values in Rails `params`."
        COERCION_OPTIONS = %i[coerce_date_times coerce_form_params coerce_path_params coerce_query_params].freeze

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          return unless node.receiver&.send_type? && node.receiver.method?(:middleware)

          options = RuboCop::Committee::OptionsHash.middleware(node)
          return unless options
          return if RuboCop::Committee::OptionsHash.find_pair(options, :params_key)

          COERCION_OPTIONS.each do |name|
            pair = RuboCop::Committee::OptionsHash.find_pair(options, name)
            add_offense(pair) if pair&.value&.true_type?
          end
        end
      end
    end
  end
end
