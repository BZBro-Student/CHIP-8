require 'minitest/autorun'
require_relative '../lib/ChipOP'
require_relative '../lib/ChipRegister'

class ChipOPTest < Minitest::Test
    def setup
        @op = Chip8::ChipOP.new
        @gprs = Chip8::ChipRegister.new(16)
    end

    def test_set_register
        @op.Set_Register(@gprs, 1, 42)
        assert_equal 42, @gprs.read_register(1)
    end

    def test_add_to_register
        @gprs.write_register(1, 10)
        @op.Add_To_Register(@gprs, 1, 20)
        assert_equal 30, @gprs.read_register(1)
    end

    def test_add_to_register_overflow
        @gprs.write_register(1, 250)
        @gprs.write_register(0xF, 1)
        @op.Add_To_Register(@gprs, 1, 10)
        assert_equal 4, @gprs.read_register(1)
        assert_equal 1, @gprs.read_register(0xF)
    end

    def test_copy_register
        @gprs.write_register(2, 15)
        @op.Copy_Register(@gprs, 1, 2)
        assert_equal 15, @gprs.read_register(1)
        assert_equal 15, @gprs.read_register(2)
    end

    def test_bitwise_or
        @gprs.write_register(1, 12)
        @gprs.write_register(2, 10)
        @op.Bitwise_OR(@gprs, 1, 2)
        assert_equal 14, @gprs.read_register(1)
    end

    def test_bitwise_and
        @gprs.write_register(1, 12)
        @gprs.write_register(2, 10)
        @op.Bitwise_AND(@gprs, 1, 2)
        assert_equal 8, @gprs.read_register(1)
    end

    def test_bitwise_xor
        @gprs.write_register(1, 12)
        @gprs.write_register(2, 10)
        @op.Bitwise_XOR(@gprs, 1, 2)
        assert_equal 6, @gprs.read_register(1)
    end

    def test_add_registers_without_carry
        @gprs.write_register(1, 10)
        @gprs.write_register(2, 20)
        @gprs.write_register(0xF, 1)
        @op.Vx_Add_Vy(@gprs, 1, 2)
        assert_equal 30, @gprs.read_register(1)
        assert_equal 0, @gprs.read_register(0xF)
    end

    def test_add_registers_with_carry
        @gprs.write_register(1, 250)
        @gprs.write_register(2, 10)
        @op.Vx_Add_Vy(@gprs, 1, 2)
        assert_equal 4, @gprs.read_register(1)
        assert_equal 1, @gprs.read_register(0xF)
    end
end
