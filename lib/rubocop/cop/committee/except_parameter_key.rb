# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if the keys of `except` are `:headers`, `:query` or `:body`.
      #
      # Committee raises an unclear `NoMethodError` for other keys.
      #
      # @example
      #   # bad
      #   assert_request_schema_confirm(except: { header: ["authorization"] })
      #   assert_request_schema_confirm(except: { "headers" => ["authorization"] })
      #
      #   # good
      #   assert_request_schema_confirm(except: { headers: ["authorization"] })
      #
      class ExceptParameterKey < Base
        MSG = "Use `:headers`, `:query` or `:body` as the key of `except`."
        RESTRICT_ON_SEND = %i[assert_request_schema_confirm].freeze
        KEYS = %i[headers query body].freeze

        # @!method except_keys(node)
        def_node_matcher :except_keys, <<~PATTERN
          (send nil? _ (hash <(pair (sym :except) (hash $...)) ...>))
        PATTERN

        def on_send(node) # rubocop:disable InternalAffairs/OnSendWithoutOnCSend
          except_keys(node) do |pairs|
            pairs.each do |pair|
              next unless pair.pair_type?

              key = pair.key
              add_offense(key) unless key.sym_type? && KEYS.include?(key.value)
            end
          end
        end
      end
    end
  end
end
