# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if coercion is enabled without the key that Rails reads in a Rails application.
      #
      # Committee writes coerced values to `committee.params` and `committee.query_hash` by default,
      # which Rails does not read. Set `params_key` to `action_dispatch.request.request_parameters`
      # for the request body, and `query_hash_key` to `action_dispatch.request.query_parameters`
      # for the query parameters.
      #
      # `coerce_path_params` is not checked, because Rails overwrites `params` with the path
      # parameters of the router.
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
      #   # bad
      #   config.middleware.use Committee::Middleware::RequestValidation,
      #                         schema_path: "docs/openapi.yaml", coerce_query_params: true
      #
      #   # good
      #   config.middleware.use Committee::Middleware::RequestValidation,
      #                         schema_path: "docs/openapi.yaml", coerce_query_params: true,
      #                         query_hash_key: "action_dispatch.request.query_parameters"
      #
      class CoercionWithoutParamsKey < Base
        MSG = "Set `%<key>s` to reflect coerced values in Rails `params`."
        KEYS = {
          coerce_date_times: :params_key,
          coerce_form_params: :params_key,
          coerce_query_params: :query_hash_key
        }.freeze

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          return unless node.receiver&.send_type? && node.receiver.method?(:middleware)

          options = RuboCop::Committee::OptionsHash.middleware(node)
          return unless options && node.first_argument.const_name == "Committee::Middleware::RequestValidation"

          KEYS.each do |name, key|
            next if RuboCop::Committee::OptionsHash.find_pair(options, key)

            pair = RuboCop::Committee::OptionsHash.find_pair(options, name)
            add_offense(pair, message: format(MSG, key: key)) if pair&.value&.true_type?
          end
        end
      end
    end
  end
end
