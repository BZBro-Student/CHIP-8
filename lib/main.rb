# frozen_string_literal: true
require_relative 'Chip8'
class Main
  rom = File.binread(ARGV[0])
  Chip8::Chip8.new(rom).start
end
