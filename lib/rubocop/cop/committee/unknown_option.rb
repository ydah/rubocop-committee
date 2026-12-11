# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check for options that committee does not read.
      #
      # Committee silently ignores unknown keys and string keys.
      # Test helpers also ignore middleware-only options such as `raise`.
      #
      # @example
      #   # bad
      #   use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", raise_error: true
      #
      #   # good
      #   use Committee::Middleware::RequestValidation, schema_path: "docs/openapi.yaml", raise: true
      #
      #   # bad
      #   def committee_options
      #     @committee_options ||= { "schema_path" => "docs/openapi.yaml", raise: true }
      #   end
      #
      #   # good
      #   def committee_options
      #     @committee_options ||= { schema_path: "docs/openapi.yaml" }
      #   end
      #
      class UnknownOption < Base
        include RuboCop::NameSimilarity

        MSG = "`%<name>s` is not a known committee option."
        MSG_SUGGESTION = "`%<name>s` is not a known committee option. Did you mean `%<suggestion>s`?"
        MSG_STRING_KEY = "Use a symbol key. Committee does not read string keys."
        MSG_PARSER_OPTION = "Pass `%<name>s` via `parser_options` of `Committee::Drivers.load_from_file`."
        MSG_MIDDLEWARE_ONLY = "`%<name>s` is not used by committee test helpers."

        SCHEMA_OPTIONS = %i[schema schema_path strict_reference_validation].freeze
        VALIDATOR_OPTIONS = %i[
          allow_blank_structures allow_empty_date_and_datetime allow_form_params allow_get_body
          allow_non_get_query_params allow_query_params check_content_type check_header
          coerce_date_times coerce_form_params coerce_path_params coerce_query_params coerce_recursive
          coerce_response_values deserialize_parameters headers_key optimistic_json
          parameter_overwite_by_rails_rule parameter_overwrite_by_rails_rule params_key
          parse_response_by_content_type path_hash_key prefix query_hash_key request_body_hash_key
          strict_query_params strict_response_content_type validate_success_only
        ].freeze
        MIDDLEWARE_OPTIONS = (SCHEMA_OPTIONS + VALIDATOR_OPTIONS + %i[
          accept_request_filter cache call error_class error_handler ignore_error raise strict
          streaming_content_parsers
        ]).freeze
        TEST_OPTIONS = (SCHEMA_OPTIONS + VALIDATOR_OPTIONS + %i[
          old_assert_behavior schema_coverage test_failure_handler
        ]).freeze
        PARSER_OPTIONS = %i[strict_specification_version allow_3_2_features].freeze
        SUGGESTIONS = { raise_error: :raise }.freeze

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          options = RuboCop::Committee::OptionsHash.middleware(node)
          check(options, MIDDLEWARE_OPTIONS) if options
        end

        def on_def(node)
          options = RuboCop::Committee::OptionsHash.test(node)
          check(options, TEST_OPTIONS) if options
        end

        def on_block(node)
          options = RuboCop::Committee::OptionsHash.test(node)
          check(options, TEST_OPTIONS) if options
        end
        alias on_numblock on_block
        alias on_itblock on_block

        private

        def check(options, known_options)
          options.pairs.each do |pair|
            key = pair.key
            if key.str_type?
              add_offense(key, message: MSG_STRING_KEY)
            elsif key.sym_type? && !known_options.include?(key.value)
              add_offense(key, message: message_for(key.value, known_options))
            end
          end
        end

        def message_for(name, known_options)
          return format(MSG_PARSER_OPTION, name: name) if PARSER_OPTIONS.include?(name)
          return format(MSG_MIDDLEWARE_ONLY, name: name) if MIDDLEWARE_OPTIONS.include?(name)

          suggestion = SUGGESTIONS[name] || find_similar_name(name.to_s, known_options.map(&:to_s))
          return format(MSG, name: name) unless suggestion

          format(MSG_SUGGESTION, name: name, suggestion: suggestion)
        end
      end
    end
  end
end
