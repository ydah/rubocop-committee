# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check for unused schema coverage setup without any report call.
      #
      # @example
      #   # bad
      #   before(:all) do
      #     @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
      #   end
      #
      #   # good
      #   before(:all) do
      #     @schema_coverage = Committee::Test::SchemaCoverage.new(schema)
      #   end
      #
      #   after(:all) do
      #     @schema_coverage.report
      #   end
      #
      class UnusedSchemaCoverage < Base
        MSG = "Call `report` or `report_flatten` when schema coverage is set up."

        EXAMPLE_GROUP_METHODS = %i[describe context feature].freeze

        # @!method schema_coverage_assignments(node)
        def_node_search :schema_coverage_assignments, <<~PATTERN
          ({ivasgn lvasgn} _ (send (const (const (const {nil? cbase} :Committee) :Test) :SchemaCoverage) :new ...))
        PATTERN

        # @!method reported_variables(node)
        def_node_search :reported_variables, <<~PATTERN
          (send {({ivar lvar} $_) (send nil? $_)} {:report :report_flatten})
        PATTERN

        # Variables passed to a method, such as a helper that reports the coverage.
        # @!method passed_variables(node)
        def_node_search :passed_variables, <<~PATTERN
          (send _ !:[]= <({ivar lvar} $_) ...>)
        PATTERN

        def on_block(node)
          return unless example_group?(node)

          reported = reported_variables(node).to_a + passed_variables(node).to_a
          schema_coverage_assignments(node).each do |assignment|
            add_offense(assignment) unless reported.include?(assignment.name)
          end
        end
        alias on_numblock on_block
        alias on_itblock on_block

        private

        def example_group?(node)
          send_node = node.send_node
          return false unless send_node&.send_type?

          EXAMPLE_GROUP_METHODS.include?(send_node.method_name)
        end
      end
    end
  end
end
