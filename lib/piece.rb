# frozen_string_literal: true

class Piece
  attr_reader :icon
  def initialize (location, color)
    @location = location
    @color = color
    @icon = nil
  end

  def to_s
    self.icon
  end

  private

  def up(location, shift)
    return north(location, shift) if @color == 'white'
    return south(location, shift) if @color == 'black'
  end

  def down(location, shift)
    return north(location, shift) if @color == 'black'
    return south(location, shift) if @color == 'white'
  end

  def left(location, shift)
    return west(location, shift) if @color == 'white'
    return east(location, shift) if @color == 'black'
  end

  def right(location, shift)
    return west(location, shift) if @color == 'black'
    return east(location, shift) if @color == 'white'
  end

  def north(location, shift)
    new_loc = location[0] + (location[1].to_i + shift).to_s
    return false unless /^[a-h][1-8]$/i.match?(new_loc)
    return new_loc
  end

  def south(location, shift)
    new_loc = location[0] + (location[1].to_i - shift).to_s
    return false unless /^[a-h][1-8]$/i.match?(new_loc)
    return new_loc
  end

  def west(location, shift)
    new_loc = (location[0].ord - shift).chr + location[1]
    return false unless /^[a-h][1-8]$/i.match?(new_loc)
    return new_loc
  end

  def east(location, shift)
    new_loc = (location[0].ord + shift).chr + location[1]
    return false unless /^[a-h][1-8]$/i.match?(new_loc)
    return new_loc
  end
end