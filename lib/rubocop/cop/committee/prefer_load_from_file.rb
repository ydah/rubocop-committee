# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Prefer `Committee::Drivers.load_from_file` to load a schema in tests.
      #
      # Only `load_from_file` caches the parsed schema across examples.
      # Other loaders parse the whole schema again in every example.
      #
      # @example
      #   # bad
      #   def committee_options
      #     { schema: Committee::Drivers.load_from_yaml("docs/openapi.yaml") }
      #   end
      #
      #   # bad
      #   def committee_options
      #     { schema: Committee::Drivers.load_from_data(YAML.load_file("docs/openapi.yaml")) }
      #   end
      #
      #   # good
      #   def committee_options
      #     { schema: Committee::Drivers.load_from_file("docs/openapi.yaml") }
      #   end
      #
      #   # good
      #   def committee_options
      #     { schema_path: "docs/openapi.yaml" }
      #   end
      #
      class PreferLoadFromFile < Base
        extend AutoCorrector

        MSG = "Use `Committee::Drivers.load_from_file` to cache the parsed schema across examples."
        RESTRICT_ON_SEND = %i[load_from_yaml load_from_json load_from_data].freeze
        CORRECTABLE_EXTENSIONS = %w[.json .yaml .yml].freeze

        # @!method committee_drivers?(node)
        def_node_matcher :committee_drivers?, <<~PATTERN
          (const (const {nil? cbase} :Committee) :Drivers)
        PATTERN

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          return unless committee_drivers?(node.receiver)

          add_offense(node.loc.selector) do |corrector|
            next unless load_from_file_compatible?(node)

            corrector.replace(node.loc.selector, "load_from_file")
          end
        end

        private

        def load_from_file_compatible?(node)
          return false if node.method?(:load_from_data)

          path = node.first_argument
          path&.str_type? && CORRECTABLE_EXTENSIONS.include?(File.extname(path.value))
        end
      end
    end
  end
end
