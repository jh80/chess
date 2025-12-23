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
    moves << forward_sq if open?(board.sq(forward_sq))
    moves << l_diag_coords if l_diag_coords && my_opponent?(board.sq(l_diag_coords))
    moves << r_diag_coords if r_diag_coords && my_opponent?(board.sq(r_diag_coords))
    moves << up(2) if  have_not_moved? && open?(board.sq(up(2))) && open?(board.sq(forward_sq))
    moves
  end

  def find_move_type(move_to, board)
    
  end

  def mark_enp_pawns(move_to)
    
  end
  private

  def have_not_moved?
    return true if location[1] == '2' && color == 'white'
    return true if location[1] == '7' && color == 'black'
  end
end