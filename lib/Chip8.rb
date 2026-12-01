require_relative 'ChipMem'
require_relative 'ChipRegister'
require_relative 'ChipStack'
require_relative 'ChipOP'
require_relative 'ChipKeyboard'
require_relative 'ChipDisplay'

module Chip8
    class Chip8 < ChipOP
        CYCLES_PER_FRAME = 10
        def initialize(rom)
            @memory = ::Chip8::ChipMem.new
            @gprs = ::Chip8::ChipRegister.new(16) #GPRs[0xF] is our flag register
            @ir = ::Chip8::ChipRegister.new(1)
            @sp = ::Chip8::ChipRegister.new(1)
            @pc = ::Chip8::ChipRegister.new(1)
            @stack = ::Chip8::ChipStack.new(16)
            @sound = ::Chip8::SoundRegister.new
            @delay = ::Chip8::DelayRegister.new
            @keyboard = ::Chip8::ChipKeyboard.new
            @display = ::Chip8::ChipDisplay.new
            @window = ::Chip8::ChipDisplayWindow.new(@display, @keyboard)
            @pc.write_register(0,0x200)
            @memory.mass_write(@pc.read_register(0),rom)
        end

        def start
            @window.run do
                CYCLES_PER_FRAME.times { performOp(getOp) }

                now = Time.now
                @delay.timed_countdown(now)
                @sound.timed_countdown(now)
            end
        end

        def unknown(opcode)
            warn "Unknown opcode: 0x#{opcode.to_s(16).rjust(4, '0')}"
            System_Jump()
        end
        def getOp()
            pc = @pc.read_register(0)
            high = @memory.read_ram(pc)
            low = @memory.read_ram(pc+1)

            @pc.write_register(0, (pc+2) & 0xFFFF)

            (high << 8) | low
        end
        
        def performOp(opcode)
            nibble = (opcode & 0xF000) >> 12
            x = (opcode & 0x0F00) >> 8
            y = (opcode & 0x00F0) >> 4
            n = opcode & 0x000F
            kk = opcode & 0x00FF
            nnn = opcode & 0x0FFF

            case nibble
            when 0x0
                case opcode
                when 0x00E0 then Display_Clear(@display)
                when 0x00EE then Return(@pc, @stack, @sp)
                else System_Jump()
                end
            when 0x1 then Program_Jump(@pc, nnn)
            when 0x2 then Routine_Call(@pc, @stack, @sp, nnn)
            when 0x3 then Skip_If_Equal(@pc, @gprs, x, kk)
            when 0x4 then Skip_If_Not_Equal(@pc, @gprs, x, kk)
            when 0x5 then Skip_If_Reg_Equal(@pc, @gprs, x, y)
            when 0x6 then Set_Register(@gprs, x, kk)
            when 0x7 then Add_To_Register(@gprs, x, kk)
            when 0x8
                case n
                when 0x0 then Copy_Register(@gprs, x, y)
                when 0x1 then Bitwise_OR(@gprs, x, y)
                when 0x2 then Bitwise_AND(@gprs, x, y)
                when 0x3 then Bitwise_XOR(@gprs, x, y)
                when 0x4 then Vx_Add_Vy(@gprs, x, y)
                when 0x5 then Vx_subtract_Vy(@gprs, x, y)
                when 0x6 then Shift_Right(@gprs, x)
                when 0x7 then Vy_subtract_Vx(@gprs, x, y)
                when 0xE then Shift_Left(@gprs, x)
                else unknown(opcode)
                end
            when 0x9 then Skip_If_Reg_Not_Equal(@pc, @gprs, x, y)
            when 0xA then Set_Index_Register(@ir, nnn)
            when 0xB then Jump_Plus_V0(@pc, @gprs, nnn)
            when 0xC then Random_Byte(@gprs, x, kk)
            when 0xD then Draw_Sprite(@gprs, @ir, @memory, @display, x, y, n)
            when 0xE
                case kk
                when 0x9E then Skip_If_Key_Pressed(@pc, @gprs, @keyboard, x)
                when 0xA1 then Skip_If_Key_Not_Pressed(@pc, @gprs, @keyboard, x)
                else unknown(opcode)
                end
            when 0xF
                case kk
                when 0x07 then Load_Delay_Timer(@gprs, @delay, x)
                when 0x0A then Wait_For_Key_Press(@gprs, @keyboard, x)
                when 0x15 then Set_Delay_Timer(@gprs, @delay, x)
                when 0x18 then Set_Sound_Timer(@gprs, @sound, x)
                when 0x1E then Add_To_Index_Register(@gprs, @ir, x)
                when 0x29 then Load_Font_Address(@gprs, @ir, x)
                when 0x33 then Store_BCD(@gprs, @ir, @memory, x)
                when 0x55 then Store_Registers(@gprs, @ir, @memory, x)
                when 0x65 then Load_Registers(@gprs, @ir, @memory, x)
                else unknown(opcode)
                end
            end
        end
    end
end
