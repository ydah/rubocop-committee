# frozen_string_literal: true

module RuboCop
  module Committee
    module RequestMethod
      METHODS = %i[get post put patch delete head options].freeze

      def self.call?(send_node)
        return false unless send_node.receiver.nil?

        return true if METHODS.include?(send_node.method_name)
        return send_node.arguments? if send_node.method?(:request)

        send_node.method?(:process) && send_node.first_argument&.sym_type?
      end
    end
  end
end
