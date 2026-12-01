module Chip8
    class ChipOP
        #0nnn
        def System_Jump
            #noop - ignored by interpretor
        end
        #00E0
        def Display_Clear(display)
            display.clear
        end
        #00EE
        def Return(pc, stack, sp)
            pc.write_register(0, stack.pop(sp))
        end
        #1nnn
        def Program_Jump(pc, address)
            pc.write_register(0,address)
        end
        #2nnn
        def Routine_Call(pc, stack, sp, address)
            stack.push(sp,pc.read_register(0))
            pc.write_register(0,address)
        end
        #3xkk
        def Skip_If_Equal(pc, gp_reg, reg_num, value)
            if gp_reg.read_register(reg_num) == value
                pc.write_register(0, pc.read_register(0) + 2)
            end
        end
        #4xkk
        def Skip_If_Not_Equal(pc, gp_reg, reg_num, value)
            if gp_reg.read_register(reg_num) != value
                pc.write_register(0, pc.read_register(0) + 2)
            end
        end
        #5xy0
        def Skip_If_Reg_Equal(pc, gp_reg, reg_num1, reg_num2)
            if gp_reg.read_register(reg_num1) == gp_reg.read_register(reg_num2)
                pc.write_register(0, pc.read_register(0) + 2)
            end
        end
        #6xkk
        def Set_Register(gp_reg, reg_num, value)
            gp_reg.write_register(reg_num, value)
        end
        #7xkk
        def Add_To_Register(gp_reg, reg_num, value)
            vx = gp_reg.read_register(reg_num)
            gp_reg.write_register(reg_num, (vx + value) & 0xFF)
        end
        #8xy0
        def Copy_Register(gp_reg, reg_num1, reg_num2)
            vy = gp_reg.read_register(reg_num2)
            gp_reg.write_register(reg_num1, vy)
        end
        #8xy1
        def Bitwise_OR(gp_reg, reg_num1, reg_num2)
            vx = gp_reg.read_register(reg_num1)
            vy = gp_reg.read_register(reg_num2)

            gp_reg.write_register(reg_num1, vx | vy)
        end
        #8xy2
        def Bitwise_AND(gp_reg, reg_num1, reg_num2)
            vx = gp_reg.read_register(reg_num1)
            vy = gp_reg.read_register(reg_num2)

            gp_reg.write_register(reg_num1, vx & vy)
        end
        #8xy3
        def Bitwise_XOR(gp_reg, reg_num1, reg_num2)
            vx = gp_reg.read_register(reg_num1)
            vy = gp_reg.read_register(reg_num2)

            gp_reg.write_register(reg_num1, vx ^ vy)
        end
        #8xy4
        def Vx_Add_Vy(gp_reg, reg_num1, reg_num2)
            vx = gp_reg.read_register(reg_num1)
            vy = gp_reg.read_register(reg_num2)
            sum = vx + vy

            gp_reg.write_register(reg_num1, sum & 0xFF)
            if sum > 0xFF
                gp_reg.write_register(0xF, 1)
            else
                gp_reg.write_register(0xF, 0)
            end
        end
        #8xy5
        def Vx_subtract_Vy(gp_reg, reg_num1, reg_num2)
            vx = gp_reg.read_register(reg_num1)
            vy = gp_reg.read_register(reg_num2)

            gp_reg.write_register(reg_num1,(vx-vy) & 0xFF)
            if vx >= vy
                gp_reg.write_register(0xF, 1)
            else
                gp_reg.write_register(0xF, 0)
            end
        end
        #8xy6
        def Shift_Right(gp_reg, reg_num)
            vx = gp_reg.read_register(reg_num)

            gp_reg.write_register(reg_num, (vx >> 1) & 0xFF)
            gp_reg.write_register(0xF,(vx & 0x1))
        end
        #8xy7
        def Vy_subtract_Vx(gp_reg, reg_num1, reg_num2)
            vx = gp_reg.read_register(reg_num1)
            vy = gp_reg.read_register(reg_num2)

            gp_reg.write_register(reg_num1,(vy-vx) & 0xFF)
            if vy >= vx
                gp_reg.write_register(0xF, 1)
            else
                gp_reg.write_register(0xF, 0)
            end
        end
        #8xyE
        def Shift_Left(gp_reg, reg_num)
            vx = gp_reg.read_register(reg_num)

            gp_reg.write_register(reg_num, (vx << 1) & 0xFF)
            gp_reg.write_register(0xF, (vx >> 7) & 0x1)
        end
        #9xy0
        def Skip_If_Reg_Not_Equal(pc, gp_reg, reg_num1, reg_num2)
            vx = gp_reg.read_register(reg_num1)
            vy = gp_reg.read_register(reg_num2)
            if vx != vy
                pc.write_register(0, pc.read_register(0) + 2)
            end
        end
        #Annn
        def Set_Index_Register(i_reg, addr)
            i_reg.write_register(0, addr & 0xFFF)
        end
        #Bnnn
        def Jump_Plus_V0(pc, gp_reg, addr)
            v0 = gp_reg.read_register(0)
            pc.write_register(0, (addr+v0) & 0xFFF)
        end
        #Cxkk
        def Random_Byte(gp_reg, reg_num, kk)
            rand_num = rand(256)
            gp_reg.write_register(reg_num, (rand_num & kk) & 0xFF)
        end
        #Dxyn
        def Draw_Sprite(gp_reg, ir, memory, display, reg_num1, reg_num2, height)
            x = gp_reg.read_register(reg_num1)
            y = gp_reg.read_register(reg_num2)
            address = ir.read_register(0)
            sprite = []
 
            (0...height).each do |i|
                sprite.push(memory.read_ram(address + i))
            end

            collision = display.draw_sprite(x, y, sprite)

            if collision
                gp_reg.write_register(0xF, 1)
            else
                gp_reg.write_register(0xF, 0)
            end
        end
        #Ex9E
        def Skip_If_Key_Pressed(pc, gp_reg, keyboard, reg_num)
            key = gp_reg.read_register(reg_num)

            if keyboard.pressed?(key)
                pc.write_register(0, pc.read_register(0) + 2)
            end
        end
        #ExA1
        def Skip_If_Key_Not_Pressed(pc, gp_reg, keyboard, reg_num)
            key = gp_reg.read_register(reg_num)

            if !keyboard.pressed?(key)
                pc.write_register(0, pc.read_register(0) + 2)
            end
        end
        #Fx07
        def Load_Delay_Timer(gp_reg, delay_time, reg_num)
            gp_reg.write_register(reg_num,delay_time.read_register(0) & 0xFF)
        end
        #Fx0A
        def Wait_For_Key_Press(gp_reg, keyboard, reg_num)
            key =  nil

            while key.nil?
                key = keyboard.pressed_key
                sleep(0.01) if key.nil?
            end

            gp_reg.write_register(reg_num, key)
        end
        #Fx15
        def Set_Delay_Timer(gp_reg, delay_time, reg_num)
            delay_time.write_register(0, gp_reg.read_register(reg_num))
        end
        #Fx18
        def Set_Sound_Timer(gp_reg, sound_time, reg_num)
            sound_time.write_register(0, gp_reg.read_register(reg_num))
        end
        #Fx1E
        def Add_To_Index_Register(gp_reg, ir, reg_num)
            value = ir.read_register(0) + gp_reg.read_register(reg_num)
            ir.write_register(0, value & 0xFFFF)
        end
        #Fx29
        def Load_Font_Address(gp_reg, ir, reg_num)
            value = gp_reg.read_register(reg_num) & 0xF
            ir.write_register(0, 0x050 + value * 5)
        end

        #Fx33
        def Store_BCD(gp_reg, ir, memory, reg_num)
            value = gp_reg.read_register(reg_num)
            address = ir.read_register(0)

            memory.write_ram(address, value / 100)
            memory.write_ram(address + 1, (value / 10) % 10)
            memory.write_ram(address + 2, value % 10)
        end

        #Fx55
        def Store_Registers(gp_reg, ir, memory, reg_num)
            address = ir.read_register(0)

            (0..reg_num).each do |i|
                memory.write_ram(address + i, gp_reg.read_register(i))
            end
        end

        #Fx65
        def Load_Registers(gp_reg, ir, memory, reg_num)
            address = ir.read_register(0)

            (0..reg_num).each do |i|
                gp_reg.write_register(i, memory.read_ram(address + i))
            end
        end
    end
end
