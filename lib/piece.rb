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
end