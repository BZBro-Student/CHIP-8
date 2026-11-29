module Chip8
    # Graphics-independent 64 x 32 monochrome framebuffer.
    class ChipDisplay
        WIDTH = 64
        HEIGHT = 32
        ON = 1
        OFF = 0

        def initialize
            @pixels = Array.new(HEIGHT) { Array.new(WIDTH, OFF) }
        end

        # Clears the framebuffer; the renderer updates on its next frame.
        def clear
            @pixels.each { |row| row.fill(OFF) }
            self
        end

        def pixel(x, y)
            validate_pixel!(x, y)
            @pixels[y][x]
        end

        def on?(x, y)
            pixel(x, y) == ON
        end

        def set_pixel(x, y, value)
            validate_pixel!(x, y)
            unless value == ON || value == OFF
                raise ArgumentError, 'Pixel value must be 0 or 1'
            end
            @pixels[y][x] = value
        end

        # XOR 8-pixel-wide sprite rows. Wrap both edges, and return true
        # if any lit pixel was erased (the collision value for VF).
        def draw_sprite(start_x, start_y, sprite)
            sprite = sprite.bytes if sprite.is_a?(String)
            collision = false
            sprite.each_with_index do |byte, row|
                y = (start_y + row) % HEIGHT
                8.times do |bit|
                    next if ((byte >> (7 - bit)) & 1) == 0
                    x = (start_x + bit) % WIDTH
                    collision = true if @pixels[y][x] == ON
                    @pixels[y][x] ^= 1
                end
            end
            collision
        end

        # A copy in row-major order, useful for tests or other renderers.
        def to_a
            @pixels.flatten
        end

        private

        def validate_pixel!(x, y)
            unless x.is_a?(Integer) && y.is_a?(Integer) &&
                   x >= 0 && x < WIDTH && y >= 0 && y < HEIGHT
                raise IndexError, 'Pixel out of bounds'
            end
        end
    end

    # A thin, optional Ruby2D adapter. It does not own the VM or execute
    # opcodes. Pass a short block to run once per frame when integrating.
    class ChipDisplayWindow
        PIXEL_SIZE = 10
        BACKGROUND = '#101010'
        FOREGROUND = '#9BE564'

        def initialize(display, keyboard)
            @display = display
            @keyboard = keyboard
            @squares = Array.new(ChipDisplay::HEIGHT) { Array.new(ChipDisplay::WIDTH) }
        end

        def run(&frame)
            require 'ruby2d'
            Ruby2D::Window.set(width: ChipDisplay::WIDTH * PIXEL_SIZE,
                               height: ChipDisplay::HEIGHT * PIXEL_SIZE,
                               title: 'CHIP-8', background: BACKGROUND, fps_cap: 60)
            Ruby2D::Window.on(:key_down) { |event| @keyboard.key_down(event.key) }
            Ruby2D::Window.on(:key_up) { |event| @keyboard.key_up(event.key) }
            Ruby2D::Window.update do
                frame.call if frame
                refresh
            end
            Ruby2D::Window.show
        end

        def refresh
            ChipDisplay::HEIGHT.times do |y|
                ChipDisplay::WIDTH.times do |x|
                    lit = @display.on?(x, y)
                    square = @squares[y][x]
                    if lit && square.nil?
                        @squares[y][x] = Ruby2D::Square.new(
                            x: x * PIXEL_SIZE, y: y * PIXEL_SIZE,
                            size: PIXEL_SIZE, color: FOREGROUND
                        )
                    elsif !lit && square
                        square.remove
                        @squares[y][x] = nil
                    end
                end
            end
        end
    end
end