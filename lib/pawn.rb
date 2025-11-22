# frozen_string_literal: true

class Pawn
  attr_reader :icon, :color
  attr_accessor :location
  def initialize
    @icon = nil
    @location = nil
    @color = nil
  end
end