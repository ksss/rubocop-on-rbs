# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Layout
        # Checks for unnecessary spacing between tokens.
        #
        # @example
        #   # bad
        #   def   foo:   ()   ->   void
        #
        #   # good
        #   def foo: () -> void
        #
        class ExtraSpacing < RuboCop::RBS::CopBase
          extend AutoCorrector

          MSG = 'Unnecessary spacing detected.'

          # Gives the same `[line, column]` as `RBS::Buffer#pos_to_loc`, for positions
          # given in ascending order. It walks the lines once instead of running a
          # binary search for each position, which `RBS::Location#start_line` does
          # for every token.
          class LineCursor
            # @rbs @ranges: Array[Range[Integer]]
            # @rbs @index: Integer

            #: (::RBS::Buffer buffer) -> void
            def initialize(buffer)
              @ranges = buffer.ranges
              @index = 0
            end

            #: (Integer pos) -> [Integer, Integer]
            def loc(pos)
              @index += 1 while @index < @ranges.size && @ranges[@index].end < pos

              range = @ranges[@index]
              range ? [@index + 1, pos - range.begin] : [@ranges.size + 1, 0]
            end
          end

          def on_rbs_new_investigation
            aligned_comments = aligned_locations()
            tokens = processed_rbs_source.tokens.reject { |t| t.type == :tTRIVIA }
            cursor = LineCursor.new(processed_rbs_source.buffer)
            tokens.each_cons(2) do |a, b|
              next unless a&.location
              next unless b&.location

              a_end_line, = cursor.loc(a.location.end_pos)
              b_start_line, = cursor.loc(b.location.start_pos)
              if (b.type == :tCOMMENT || b.type == :tLINECOMMENT)
                next if aligned_comments.include?(b_start_line)
              end
              next if a_end_line != b_start_line
              next if a.location.end_pos + 1 >= b.location.start_pos

              space = range_between(a.location.end_pos, b.location.start_pos - 1)
              add_offense(space) do |corrector|
                corrector.remove(space)
              end
            end
          end

          #: () -> ::Set[Integer]
          def aligned_locations
            comments = processed_rbs_source.tokens.select(&:comment?)
            cursor = LineCursor.new(processed_rbs_source.buffer)
            Set.new.tap do |aligned|
              comments.map { |comment| cursor.loc(comment.location.start_pos) }.each_cons(2) do |loc1, loc2|
                next unless loc1
                next unless loc2

                if loc1[1] == loc2[1]
                  aligned << loc1[0] << loc2[0]
                end
              end
            end
          end
        end
      end
    end
  end
end
