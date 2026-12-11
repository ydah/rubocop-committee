# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if `Committee::Test::SchemaCoverage` is created in a `before(:each)` hook.
      #
      # A coverage created for each example cannot aggregate the coverage of
      # the whole example group, and it is not visible from `after(:all)`.
      #
      # @example
      #   # bad
      #   before do
      #     @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
      #   end
      #
      #   # good
      #   before(:all) do
      #     @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
      #   end
      #
      class SchemaCoverageLifecycle < Base
        MSG = "Create `Committee::Test::SchemaCoverage` in `before(:all)` to share it across examples."
        EACH_SCOPES = %i[each example].freeze

        # @!method each_hook?(node)
        def_node_matcher :each_hook?, <<~PATTERN
          (block (send nil? :before $...) ...)
        PATTERN

        # @!method schema_coverage_new(node)
        def_node_search :schema_coverage_new, <<~PATTERN
          $(send (const (const (const {nil? cbase} :Committee) :Test) :SchemaCoverage) :new ...)
        PATTERN

        def on_block(node) # rubocop:disable InternalAffairs/NumblockHandler, InternalAffairs/ItblockHandler
          each_hook?(node) do |args|
            next unless each_scope?(args)

            schema_coverage_new(node) { |new_node| add_offense(new_node) }
          end
        end

        private

        def each_scope?(args)
          scope = args.first
          scope.nil? || scope.hash_type? || (scope.sym_type? && EACH_SCOPES.include?(scope.value))
        end
      end
    end
  end
end
