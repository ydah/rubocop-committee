# frozen_string_literal: true

module RuboCop
  module Cop
    module Committee
      # Check if `committee_options` returns a new hash on every call.
      #
      # Committee calls `committee_options` several times per assertion.
      # Without memoization, the schema is loaded again on each call and
      # values written to the returned hash are discarded.
      #
      # @example
      #   # bad
      #   def committee_options
      #     { schema: Committee::Drivers.load_from_file("docs/openapi.yaml") }
      #   end
      #
      #   # good
      #   def committee_options
      #     @committee_options ||= { schema: Committee::Drivers.load_from_file("docs/openapi.yaml") }
      #   end
      #
      class MemoizeCommitteeOptions < Base
        extend AutoCorrector

        MSG = "Memoize `committee_options` with `@committee_options ||=`."

        def on_def(node)
          return unless node.method?(:committee_options)

          hash = returned_hash(node.body)
          return unless hash

          add_offense(hash) do |corrector|
            next unless node.body.equal?(hash)

            corrector.insert_before(hash, "@committee_options ||= ")
          end
        end

        private

        def returned_hash(body)
          return body if body&.hash_type?

          body.children.last if body&.begin_type? && body.children.last.hash_type?
        end
      end
    end
  end
end
