# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if `old_assert_behavior` is enabled.
      #
      # With `old_assert_behavior: true`, `assert_schema_conform` validates only the response.
      #
      # @example
      #   # bad
      #   def committee_options
      #     @committee_options ||= { schema_path: "schema.yaml", old_assert_behavior: true }
      #   end
      #
      #   # bad
      #   before do
      #     @committee_options[:old_assert_behavior] = true
      #   end
      #
      #   # good
      #   def committee_options
      #     @committee_options ||= { schema_path: "schema.yaml" }
      #   end
      #
      class OldAssertBehavior < Base
        MSG = "Do not enable `old_assert_behavior`. It skips request validation in `assert_schema_conform`."
        RESTRICT_ON_SEND = %i[[]=].freeze

        # @!method enable_old_assert_behavior?(node)
        def_node_matcher :enable_old_assert_behavior?, <<~PATTERN
          (send {(ivar :@committee_options) (send nil? :committee_options)} :[]= (sym :old_assert_behavior) true)
        PATTERN

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          add_offense(node) if enable_old_assert_behavior?(node)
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
          return unless options

          pair = RuboCop::Committee::OptionsHash.find_pair(options, :old_assert_behavior)
          add_offense(pair) if pair&.value&.true_type?
        end
      end
    end
  end
end
