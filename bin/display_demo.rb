#!/usr/bin/env ruby

require_relative '../lib/ChipMem'
require_relative '../lib/ChipDisplay'
require_relative '../lib/ChipKeyboard'

display = Chip8::ChipDisplay.new
keyboard = Chip8::ChipKeyboard.new
memory = Chip8::ChipMem.new
window = Chip8::ChipDisplayWindow.new(display, keyboard)

window.run do
    display.clear

    # Draw the 16 CHIP-8 font characters in two rows.
    16.times do |digit|
        glyph = memory.mass_read(0x050 + digit * 5, 5)
        display.draw_sprite((digit % 8) * 8, (digit / 8) * 6, glyph)
    end

    # Draw a marker for the currently held key.
    unless keyboard.pressed_key.nil?
        display.draw_sprite(
            keyboard.pressed_key * 4, 26,
            [0xF0, 0x90, 0x90, 0xF0]
        )
    end
end