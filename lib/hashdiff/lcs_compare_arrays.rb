# frozen_string_literal: true

module Hashdiff
  # @private
  # Used to compare arrays using the lcs algorithm
  class LcsCompareArrays
    class << self
      def call(obj1, obj2, opts = {})
        result = []

        sections = []
        Hashdiff.diff_array_lcs(obj1, obj2, opts) do |lcs, unmatched_sections|
          sections = unmatched_sections
          # use a's index for similarity
          lcs.each do |pair|
            prefix = Hashdiff.prefix_append_array_index(opts[:prefix], pair[0], opts)

            result.concat(Hashdiff.diff_internal(obj1[pair[0]], obj2[pair[1]], opts.merge(prefix: prefix)))
          end
        end

        sections.each do |start_index, old_items, new_items|
          paired_count = [old_items.size, new_items.size].min
          old_items.size.downto(paired_count + 1) do |offset|
            change_key = Hashdiff.prefix_append_array_index(opts[:prefix], start_index + offset - 1, opts)
            result << ['-', change_key, old_items[offset - 1]]
          end

          paired_count.times do |offset|
            change_key = Hashdiff.prefix_append_array_index(opts[:prefix], start_index + offset, opts)
            result << ['~', change_key, old_items[offset], new_items[offset]]
          end

          paired_count.upto(new_items.size - 1) do |offset|
            change_key = Hashdiff.prefix_append_array_index(opts[:prefix], start_index + offset, opts)
            result << ['+', change_key, new_items[offset]]
          end
        end

        result
      end
    end
  end
end
