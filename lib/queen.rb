# frozen_string_literal: true

require_relative './piece'
require_relative './board'

class Queen < Piece
  attr_reader :icon, :color
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♛' : '♕'
  end

  def find_moves(board)
    orthogonal_moves = traverse_orthogonally_for_moves(board)
    diagonal_moves = traverse_diagonally_for_moves(board)
    orthogonal_moves + diagonal_moves
  end
end