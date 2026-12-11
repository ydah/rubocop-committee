# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if `assert_*_schema_conform` is called without making an HTTP request.
      #
      # @example
      #   # bad
      #   it 'conforms to schema' do
      #     assert_schema_conform(200)
      #   end
      #
      #   # good
      #   it 'conforms to schema' do
      #     get '/users'
      #     assert_schema_conform(200)
      #   end
      #
      # @example AdditionalRequestMethods: ['get_users']
      #   # good
      #   it 'conforms to schema' do
      #     get_users
      #     assert_schema_conform(200)
      #   end
      #
      class AssertSchemaConformWithoutRequest < Base
        MSG = "Call an HTTP request method before asserting schema conformance."

        ASSERT_METHODS = %i[
          assert_schema_conform
          assert_request_schema_confirm
          assert_response_schema_confirm
        ].freeze
        EXAMPLE_METHODS = %i[it specify example scenario].freeze
        EXAMPLE_GROUP_METHODS = %i[describe context feature].freeze
        SHARED_GROUP_METHODS = %i[shared_examples shared_examples_for shared_context].freeze

        RESTRICT_ON_SEND = ASSERT_METHODS

        def on_new_investigation
          super
          @request_helper_names = nil
        end

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          example_block = example_block_for(node)
          return unless example_block
          return if in_shared_group?(example_block)
          return if request?(example_block)
          return if request_in_group?(example_block)

          add_offense(node)
        end

        private

        def example_block_for(node)
          node.each_ancestor(:block).find { |ancestor| block_of?(ancestor, EXAMPLE_METHODS) }
        end

        # The request may be made by the example group that includes the shared group.
        def in_shared_group?(example_block)
          example_block.each_ancestor(:block).any? { |ancestor| block_of?(ancestor, SHARED_GROUP_METHODS) }
        end

        # A request in `subject`, `let`, `let!`, a hook or a helper method may run before the assertion.
        def request_in_group?(example_block)
          group_statements(example_block).any? do |statement|
            !block_of?(statement, EXAMPLE_GROUP_METHODS + EXAMPLE_METHODS) && request?(statement)
          end
        end

        # Returns the statements directly in the example groups enclosing the example.
        def group_statements(example_block)
          example_block.each_ancestor(:block).flat_map do |ancestor|
            next [] unless block_of?(ancestor, EXAMPLE_GROUP_METHODS)

            body = ancestor.body
            body&.begin_type? ? body.children : [body].compact
          end
        end

        def block_of?(node, method_names)
          return false unless node.block_type?

          send_node = node.send_node
          send_node.send_type? && method_names.include?(send_node.method_name)
        end

        def request?(node)
          node.each_descendant(:send).any? do |send_node|
            ::RuboCop::Committee::RequestMethod.call?(send_node) || request_helper_call?(send_node)
          end
        end

        def request_helper_call?(send_node)
          send_node.receiver.nil? && request_helper_names.include?(send_node.method_name)
        end

        # Names of methods that make an HTTP request: the configured ones and those defined in the file.
        def request_helper_names
          @request_helper_names ||= cop_config.fetch("AdditionalRequestMethods", []).map(&:to_sym) +
                                    request_helpers_in_file
        end

        def request_helpers_in_file
          processed_source.ast.each_node(:def).filter_map do |def_node|
            next unless def_node.each_descendant(:send).any? do |send_node|
              ::RuboCop::Committee::RequestMethod.call?(send_node)
            end

            def_node.method_name
          end
        end
      end
    end
  end
end
