# frozen_string_literal: true

require_relative './piece'
require_relative './board'

class Bishop < Piece
  attr_reader :icon, :color
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♝' : '♗'
  end

  def find_moves(board)
    traverse_diagonally_for_moves(board)
  end
end