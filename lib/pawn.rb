# frozen_string_literal: true

require_relative './piece'

class Pawn < Piece
  attr_reader :icon, :color
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♟' : '♙'
  end
end