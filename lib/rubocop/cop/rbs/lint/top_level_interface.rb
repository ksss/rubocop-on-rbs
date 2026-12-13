# frozen_string_literal: true

module RuboCop
  module Cop
    module RBS
      module Lint
        # Top-level namespaces are likely to conflict and should be avoided.
        #
        # @example
        #   # bad
        #   interface _Option
        #     def option: () -> untyped
        #   end
        #
        #   # good
        #   class Foo
        #     interface _Option
        #       def option: () -> untyped
        #     end
        #   end
        #
        class TopLevelInterface < RuboCop::RBS::CopBase
          # @rbs @last_end_pos: Integer?

          MSG = 'Top level interface detected.'

          def on_rbs_new_investigation
            @last_end_pos = nil
          end

          def on_rbs_class(decl)
            location = decl.location or return
            last_end_pos = @last_end_pos
            return unless last_end_pos.nil? || (last_end_pos < location.end_pos)

            @last_end_pos = location.end_pos
          end
          alias on_rbs_module on_rbs_class

          def on_rbs_interface(decl)
            location = decl.location or return
            last_end_pos = @last_end_pos
            return unless last_end_pos.nil? || (last_end_pos < location.start_pos)
            return unless decl.name.namespace.path.empty?

            range = location_to_range(location)
            add_offense(range)
          end
        end
      end
    end
  end
end
