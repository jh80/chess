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
    forward_sq = location[0] + (location[1].to_i + 1).to_s
    l_diag_sq = (location[0].ord - 1).chr + (location[1].to_i + 1).to_s
    r_diag_sq = (location[0].ord + 1).chr + (location[1].to_i + 1).to_s
    moves << forward_sq if board.squares[forward_sq[0]][forward_sq[1]] == ' '
    moves << l_diag_sq if board.squares[l_diag_sq[0]][l_diag_sq[1]] != ' '
    moves << r_diag_sq if board.squares[r_diag_sq[0]][r_diag_sq[1]] != ' '
    moves
  end
end