# frozen_string_literal: true

module RuboCop
  module Committee
    # Finds the statements that belong to the same HTTP request as a node.
    module RequestSegment
      module_function

      # Returns the sibling statements from the previous HTTP request call
      # to the statement before the next one.
      def statements(node)
        siblings = node.parent&.begin_type? ? node.parent.children : [node]
        index = siblings.index { |sibling| sibling.equal?(node) }

        first = index
        first -= 1 while first.positive? && !request?(siblings[first])
        last = index
        last += 1 while last < siblings.size - 1 && !request?(siblings[last + 1])

        siblings[first..last]
      end

      def request?(node)
        node.send_type? && RequestMethod.call?(node)
      end
    end
  end
end
