# frozen_string_literal: true

require_relative './piece'
require_relative './board'

class Pawn < Piece
  attr_reader :icon, :color
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♟' : '♙'
  end

  def find_moves(board)
    moves = []
    forward_sq = up(location, 1)
    l_diag_sq = left(forward_sq, 1)
    r_diag_sq = right(forward_sq, 1)
    moves << forward_sq if board.sq(forward_sq) == ' '
    moves << l_diag_sq if board.sq(l_diag_sq) != ' '
    moves << r_diag_sq if board.sq(r_diag_sq) != ' '
    moves
  end
end