# frozen_string_literal: true

module RuboCop
  module Committee
    # Finds option hashes passed to committee middlewares and test helpers.
    module OptionsHash
      module_function

      # Index of the middleware class in the arguments of each method that adds a middleware.
      MIDDLEWARE_ARGUMENT_INDEX = { use: 0, insert: 1, insert_before: 1, insert_after: 1, swap: 1 }.freeze

      # Returns the options of `use Committee::Middleware::*, ...` or `insert_before(..., Committee::Middleware::*, ...)`.
      def middleware(send_node)
        index = MIDDLEWARE_ARGUMENT_INDEX[send_node.method_name]
        return unless index

        klass = send_node.arguments[index]
        return unless klass&.const_type? && klass.const_name.start_with?("Committee::Middleware::")

        options = send_node.last_argument
        options if options.hash_type?
      end

      # Returns the hash returned by `def committee_options` or `let(:committee_options)`.
      def test(node)
        returned_hash(node.body) if committee_options?(node)
      end

      def find_pair(hash, name)
        hash.pairs.find { |pair| pair.key.sym_type? && pair.key.value == name }
      end

      def committee_options?(node)
        return node.method?(:committee_options) if node.def_type?

        send_node = node.send_node
        send_node.receiver.nil? && %i[let let!].include?(send_node.method_name) &&
          send_node.first_argument&.sym_type? && send_node.first_argument.value == :committee_options
      end

      def returned_hash(node)
        case node&.type
        when :hash then node
        when :begin, :or_asgn, :ivasgn then returned_hash(node.children.last)
        end
      end
    end
  end
end
