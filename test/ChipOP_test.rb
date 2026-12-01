require 'minitest/autorun'
require_relative '../lib/ChipOP'
require_relative '../lib/ChipRegister'
require_relative '../lib/ChipMem'
require_relative '../lib/ChipDisplay'
require_relative '../lib/ChipKeyboard'

class ChipOPTest < Minitest::Test
    def setup
        @op = Chip8::ChipOP.new
        @gprs = Chip8::ChipRegister.new(16)
        @ir = Chip8::ChipRegister.new(1)
        @memory = Chip8::ChipMem.new
        @pc = Chip8::ChipRegister.new(1)
        @display = Chip8::ChipDisplay.new
        @keyboard = Chip8::ChipKeyboard.new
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
        def test_set_index_register
        @op.Set_Index_Register(@ir, 0x300)
        assert_equal 0x300, @ir.read_register(0)
    end

    def test_load_font_address
        @gprs.write_register(1, 0xA)
        @op.Load_Font_Address(@gprs, @ir, 1)
        assert_equal 0x082, @ir.read_register(0)
    end

    def test_store_bcd
        @gprs.write_register(1, 235)
        @ir.write_register(0, 0x300)

        @op.Store_BCD(@gprs, @ir, @memory, 1)

        assert_equal 2, @memory.read_ram(0x300)
        assert_equal 3, @memory.read_ram(0x301)
        assert_equal 5, @memory.read_ram(0x302)
    end

    def test_store_bcd_single_digit
        @gprs.write_register(1, 7)
        @ir.write_register(0, 0x300)

        @op.Store_BCD(@gprs, @ir, @memory, 1)

        assert_equal 0, @memory.read_ram(0x300)
        assert_equal 0, @memory.read_ram(0x301)
        assert_equal 7, @memory.read_ram(0x302)
    end

    def test_store_registers
        @gprs.write_register(0, 10)
        @gprs.write_register(1, 20)
        @gprs.write_register(2, 30)
        @ir.write_register(0, 0x300)

        @op.Store_Registers(@gprs, @ir, @memory, 2)

        assert_equal 10, @memory.read_ram(0x300)
        assert_equal 20, @memory.read_ram(0x301)
        assert_equal 30, @memory.read_ram(0x302)
        assert_equal 0x300, @ir.read_register(0)
    end

    def test_load_registers
        @memory.mass_write(0x300, [10, 20, 30])
        @ir.write_register(0, 0x300)

        @op.Load_Registers(@gprs, @ir, @memory, 2)

        assert_equal 10, @gprs.read_register(0)
        assert_equal 20, @gprs.read_register(1)
        assert_equal 30, @gprs.read_register(2)
        assert_equal 0x300, @ir.read_register(0)
    end

        def test_set_sound_timer
        sound = Chip8::SoundRegister.new
        @gprs.write_register(1, 60)

        @op.Set_Sound_Timer(@gprs, sound, 1)

        assert_equal 60, sound.read_register(0)
    end

    def test_add_to_index_register
        @ir.write_register(0, 0x300)
        @gprs.write_register(1, 20)

        @op.Add_To_Index_Register(@gprs, @ir, 1)

        assert_equal 0x314, @ir.read_register(0)
    end

    def test_add_to_index_register_preserves_flag
        @ir.write_register(0, 0xFFF)
        @gprs.write_register(1, 1)
        @gprs.write_register(0xF, 1)

        @op.Add_To_Index_Register(@gprs, @ir, 1)

        assert_equal 0x1000, @ir.read_register(0)
        assert_equal 1, @gprs.read_register(0xF)
    end

    def test_jump_plus_v0
        pc = Chip8::ChipRegister.new(1)
        @gprs.write_register(0, 10)

        @op.Jump_Plus_V0(pc, @gprs, 0x300)

        assert_equal 0x30A, pc.read_register(0)
    end

    #Dxyn Tests
    def test_draw_sprite
        @gprs.write_register(1, 0)
        @gprs.write_register(2, 0)
        @ir.write_register(0, 0x300)

        @memory.mass_write(0x300, [0xF0, 0x90, 0xF0])

        @op.Draw_Sprite(@gprs, @ir, @memory, @display, 1, 2, 3)

        assert_equal 1, @display.pixel(0, 0)
        assert_equal 1, @display.pixel(1, 0)
        assert_equal 1, @display.pixel(2, 0)
        assert_equal 1, @display.pixel(3, 0)
        assert_equal 0, @gprs.read_register(0xF)
    end

    def test_draw_sprite_collision
        @gprs.write_register(1, 0)
        @gprs.write_register(2, 0)
        @ir.write_register(0, 0x300)

        @memory.mass_write(0x300, [0xF0, 0x90, 0xF0])

        @op.Draw_Sprite(@gprs, @ir, @memory, @display, 1, 2, 3)
        @op.Draw_Sprite(@gprs, @ir, @memory, @display, 1, 2, 3)

        assert_equal 0, @display.pixel(0, 0)
        assert_equal 1, @gprs.read_register(0xF)
    end

    #Ex9E Tests
    def test_skip_if_key_pressed
        @gprs.write_register(1, 0xA)
        @pc.write_register(0, 0x200)

        @keyboard.key_down('z')

        @op.Skip_If_Key_Pressed(@pc, @gprs, @keyboard, 1)

        assert_equal 0x202, @pc.read_register(0)
    end

    def test_skip_if_key_not_pressed
        @gprs.write_register(1, 0xA)
        @pc.write_register(0, 0x200)

        @op.Skip_If_Key_Not_Pressed(@pc, @gprs, @keyboard, 1)

        assert_equal 0x202, @pc.read_register(0)
    end

    #ExA1 Tests
    def test_skip_if_key_pressed_exa1
        @gprs.write_register(1, 0xA)
        @pc.write_register(0, 0x200)

        @keyboard.key_down('z')

        @op.Skip_If_Key_Not_Pressed(@pc, @gprs, @keyboard, 1)

        assert_equal 0x200, @pc.read_register(0)
    end

    def test_skip_if_key_not_pressed_exa1
        @gprs.write_register(1, 0xA)
        @pc.write_register(0, 0x200)

        @op.Skip_If_Key_Not_Pressed(@pc, @gprs, @keyboard, 1)

        assert_equal 0x202, @pc.read_register(0)
    end

    #Fx0A Tests
    def test_wait_for_key_press
        @gprs.write_register(1, 0x5)

        thread = Thread.new do
            @op.Wait_For_Key_Press(@gprs, @keyboard, 1)
        end

        sleep(0.1)
        @keyboard.key_down('w')
        thread.join(1)

        assert_equal false, thread.alive?
        assert_equal 0x5, @gprs.read_register(1)
    end
end
