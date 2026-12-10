# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check for deprecated committee options.
      #
      # When `RequireStrictReferenceValidation` is enabled, this cop also requires
      # `strict_reference_validation` to be set explicitly, because its default
      # changes to `true` in committee 6.0.
      #
      # @example
      #   # bad
      #   def committee_options
      #     @committee_options ||= { schema_path: "schema.yaml", old_assert_behavior: true }
      #   end
      #
      #   # good
      #   def committee_options
      #     @committee_options ||= { schema_path: "schema.yaml" }
      #   end
      #
      #   # bad
      #   use Committee::Middleware::RequestValidation, schema_path: "schema.yaml", parameter_overwite_by_rails_rule: false
      #
      #   # good
      #   use Committee::Middleware::RequestValidation, schema_path: "schema.yaml", parameter_overwrite_by_rails_rule: false
      #
      # @example RequireStrictReferenceValidation: false (default)
      #   # good
      #   use Committee::Middleware::RequestValidation, schema_path: "schema.yaml"
      #
      # @example RequireStrictReferenceValidation: true
      #   # bad
      #   use Committee::Middleware::RequestValidation, schema_path: "schema.yaml"
      #   Committee::Drivers.load_from_file("schema.yaml")
      #
      #   # good
      #   use Committee::Middleware::RequestValidation, schema_path: "schema.yaml", strict_reference_validation: true
      #   Committee::Drivers.load_from_file("schema.yaml", parser_options: { strict_reference_validation: true })
      #
      class DeprecatedOption < Base
        extend AutoCorrector

        MSG_OLD_ASSERT_BEHAVIOR = "Do not enable deprecated `old_assert_behavior`."
        MSG_RENAMED = "`%<old>s` is deprecated. Use `%<new>s` instead."
        MSG_STRICT_REFERENCE_VALIDATION = "Set `strict_reference_validation` explicitly. " \
                                          "Its default changes to `true` in committee 6.0."
        RENAMED_OPTIONS = { parameter_overwite_by_rails_rule: :parameter_overwrite_by_rails_rule }.freeze

        # @!method schema_loader?(node)
        def_node_matcher :schema_loader?, <<~PATTERN
          (send (const (const {nil? cbase} :Committee) :Drivers)
                {:load_from_file :load_from_yaml :load_from_json :load_from_data} ...)
        PATTERN

        # @!method strict_reference_validation?(node)
        def_node_search :strict_reference_validation?, <<~PATTERN
          (pair (sym :strict_reference_validation) _)
        PATTERN

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          if schema_loader?(node)
            check_schema_loader(node)
          else
            options = RuboCop::Committee::OptionsHash.middleware(node)
            check_options(options) if options
          end
        end

        def on_def(node)
          options = RuboCop::Committee::OptionsHash.test(node)
          return unless options

          check_options(options)
          check_old_assert_behavior(options)
        end

        def on_block(node)
          options = RuboCop::Committee::OptionsHash.test(node)
          return unless options

          check_options(options)
          check_old_assert_behavior(options)
        end
        alias on_numblock on_block
        alias on_itblock on_block

        private

        def check_options(options)
          check_renamed_options(options)
          return unless require_strict_reference_validation?
          return if RuboCop::Committee::OptionsHash.find_pair(options, :strict_reference_validation)

          schema_path = RuboCop::Committee::OptionsHash.find_pair(options, :schema_path)
          add_offense(schema_path, message: MSG_STRICT_REFERENCE_VALIDATION) if schema_path
        end

        def check_renamed_options(options)
          RENAMED_OPTIONS.each do |old_name, new_name|
            pair = RuboCop::Committee::OptionsHash.find_pair(options, old_name)
            next unless pair

            add_offense(pair.key, message: format(MSG_RENAMED, old: old_name, new: new_name)) do |corrector|
              corrector.replace(pair.key, pair.key.source.sub(old_name.to_s, new_name.to_s))
            end
          end
        end

        def check_old_assert_behavior(options)
          pair = RuboCop::Committee::OptionsHash.find_pair(options, :old_assert_behavior)
          add_offense(pair, message: MSG_OLD_ASSERT_BEHAVIOR) if pair&.value&.true_type?
        end

        def check_schema_loader(node)
          return unless require_strict_reference_validation?
          return if node.arguments.any? { |argument| strict_reference_validation?(argument) }

          add_offense(node, message: MSG_STRICT_REFERENCE_VALIDATION)
        end

        def require_strict_reference_validation?
          cop_config["RequireStrictReferenceValidation"]
        end
      end
    end
  end
end
