require 'minitest/autorun'
require_relative '../lib/ChipKeyboard'

class ChipKeyboard_test < Minitest::Test
    def setup
        @keyboard = Chip8::ChipKeyboard.new
    end

    def test_complete_keymap
        assert_equal (0..15).to_a, Chip8::ChipKeyboard::KEYMAP.values.sort
        assert_equal 0xC, @keyboard.hex_key_for('4')
        assert_equal 0x4, @keyboard.hex_key_for('Q')
        assert_equal 0x0, @keyboard.hex_key_for('x')
        assert_equal 0xF, @keyboard.hex_key_for('v')
    end

    def test_press_release_and_repeat
        assert @keyboard.key_down('1')
        assert @keyboard.key_down('1')
        assert @keyboard.pressed?(1)
        assert_equal 1, @keyboard.pressed_key
        assert @keyboard.key_up('1')
        refute @keyboard.pressed?(1)
        assert_nil @keyboard.pressed_key
    end

    def test_unknown_and_multiple_keys
        refute @keyboard.key_down('p')
        refute @keyboard.key_up('p')
        @keyboard.key_down('x')
        @keyboard.key_down('q')
        assert_equal 0, @keyboard.pressed_key
        @keyboard.key_up('x')
        assert_equal 4, @keyboard.pressed_key
        @keyboard.clear
        refute @keyboard.any_pressed?
    end
end