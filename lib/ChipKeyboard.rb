module Chip8
    # Tracks the original 16-key keypad using a similarly shaped host layout.
    class ChipKeyboard
        KEYMAP = {
            '1' => 0x1, '2' => 0x2, '3' => 0x3, '4' => 0xC,
            'q' => 0x4, 'w' => 0x5, 'e' => 0x6, 'r' => 0xD,
            'a' => 0x7, 's' => 0x8, 'd' => 0x9, 'f' => 0xE,
            'z' => 0xA, 'x' => 0x0, 'c' => 0xB, 'v' => 0xF
        }.freeze

        def initialize
            @pressed = []
        end

        def hex_key_for(host_key)
            KEYMAP[host_key.to_s.downcase]
        end

        def key_down(host_key)
            key = hex_key_for(host_key)
            return false if key.nil?

            @pressed << key unless @pressed.include?(key)
            true
        end

        def key_up(host_key)
            key = hex_key_for(host_key)
            return false if key.nil?

            @pressed.delete(key)
            true
        end

        # Ex9E and ExA1: query the hexadecimal key stored in Vx.
        def pressed?(key)
            @pressed.include?(key)
        end

        # Returns the first currently held key, or nil. Fx0A may require
        # a new press/release rather than accepting an already held key.
        def pressed_key
            @pressed.first
        end

        def any_pressed?
            !@pressed.empty?
        end

        def clear
            @pressed.clear
            self
        end
    end
end