# frozen_string_literal: true

module RuboCop
  module Committee
    # Resolves an HTTP status code from an integer, string or symbol node.
    module StatusCode
      module_function

      def value(node)
        case node&.type
        when :int then node.value
        when :str then node.value.to_i if node.value.match?(/\A\d{3}\z/)
        when :sym then symbol_to_status_code[node.value]
        end
      end

      def symbol_to_status_code
        require "rack/utils"
        Rack::Utils::SYMBOL_TO_STATUS_CODE
      rescue LoadError
        {}
      end
    end
  end
end
