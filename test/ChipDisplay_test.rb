require 'minitest/autorun'
require_relative '../lib/ChipDisplay'

class ChipDisplay_test < Minitest::Test
    def setup
        @display = Chip8::ChipDisplay.new
    end

    def test_dimensions_and_corners
        assert_equal 2048, @display.to_a.length
        assert_equal 0, @display.to_a.sum
        [[0, 0], [0, 31], [63, 0], [63, 31]].each do |x, y|
            @display.set_pixel(x, y, 1)
            assert @display.on?(x, y)
        end
    end

    def test_bounds_and_values
        [[-1, 0], [64, 0], [0, 32], [0, -1]].each do |x, y|
            assert_raises(IndexError) { @display.pixel(x, y) }
        end
        assert_raises(ArgumentError) { @display.set_pixel(0, 0, 2) }
    end

    def test_xor_collision_and_clear
        refute @display.draw_sprite(0, 0, [0xFF])
        assert_equal 8, @display.to_a.sum
        assert @display.draw_sprite(0, 0, [0xFF])
        assert_equal 0, @display.to_a.sum
        @display.set_pixel(63, 31, 1)
        @display.clear
        assert_equal 0, @display.to_a.sum
    end

    def test_wrap_and_string_sprite
        @display.draw_sprite(60, 31, "\xFF\x0F".b)
        assert_equal 1, @display.pixel(63, 31)
        assert_equal 1, @display.pixel(0, 31)
        assert_equal 1, @display.pixel(0, 0)
        assert_equal 1, @display.pixel(3, 0)
        assert_equal 0, @display.pixel(4, 0)
    end

    def test_non_overlapping_bits_do_not_collide
        @display.draw_sprite(0, 0, [0xF0])
        refute @display.draw_sprite(0, 0, [0x0F])
        assert_equal 8, @display.to_a.sum
    end
end