# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check for options that are ignored when `schema` is given.
      #
      # Committee does not read `schema_path` and `strict_reference_validation`
      # when `schema` is given. Pass `parser_options` to the schema loader instead.
      #
      # @example
      #   # bad
      #   use Committee::Middleware::RequestValidation,
      #       schema: Committee::Drivers.load_from_file("docs/openapi.yaml"),
      #       strict_reference_validation: true
      #
      #   # good
      #   use Committee::Middleware::RequestValidation,
      #       schema: Committee::Drivers.load_from_file("docs/openapi.yaml",
      #                                                 parser_options: { strict_reference_validation: true })
      #
      class OptionIgnoredWithSchema < Base
        MSG = "`%<name>s` is ignored when `schema` is given."
        IGNORED_OPTIONS = %i[schema_path strict_reference_validation].freeze

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          check(RuboCop::Committee::OptionsHash.middleware(node))
        end

        def on_def(node)
          check(RuboCop::Committee::OptionsHash.test(node))
        end

        def on_block(node)
          check(RuboCop::Committee::OptionsHash.test(node))
        end
        alias on_numblock on_block
        alias on_itblock on_block

        private

        def check(options)
          return unless options && RuboCop::Committee::OptionsHash.find_pair(options, :schema)

          IGNORED_OPTIONS.each do |name|
            pair = RuboCop::Committee::OptionsHash.find_pair(options, name)
            add_offense(pair, message: format(MSG, name: name)) if pair
          end
        end
      end
    end
  end
end
