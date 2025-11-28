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
    forward_sq = up(1)
    l_diag_coords = left(1, forward_sq)
    r_diag_coords = right(1, forward_sq)
    moves << forward_sq if board.sq(forward_sq) == ' '
    moves << l_diag_coords if my_opponent?(board.sq(l_diag_coords))
    moves << r_diag_coords if my_opponent?(board.sq(r_diag_coords))
    moves
  end

  private

  def my_opponent?(sq_contents)
    return false if open?(sq_contents)
    return false if sq_contents.color == self.color
    return true
  end

  def open?(sq_contents)
    return true if sq_contents == ' '
    false
  end
end