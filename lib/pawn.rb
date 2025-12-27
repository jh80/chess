# frozen_string_literal: true

require_relative './piece'
require_relative './board'

class Pawn < Piece
  attr_reader :icon, :color, :enp
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♟' : '♙'
    @enp = nil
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

  def mark_enp_pawns(dbl_mv_coords, board)
    enp_pawns = find_enp_pawns(dbl_mv_coords, board)
    enp_pawns.each do |pawn|
      pawn.enp = {move_to: down(1, dbl_mv_coords), take: dbl_mv_coords}
    end
    enp_pawns
  end

  protected
  def enp=(enp_mark_hash)
    @enp = enp_mark_hash
  end

  private
  def find_enp_pawns(dbl_mv_coords, board)
    west_dbl_sq = board.sq(west(1, dbl_mv_coords))
    east_dbl_sq = board.sq(east(1, dbl_mv_coords))
    include_west = opponent_pawn?(west_dbl_sq)
    include_east = opponent_pawn?(east_dbl_sq)
    west_enp_pawn_list = include_west ? [west_dbl_sq] : []
    east_enp_pawn_list = include_east ? [east_dbl_sq] : []
    west_enp_pawn_list + east_enp_pawn_list
  end

  def have_not_moved?
    return true if location[1] == '2' && color == 'white'
    return true if location[1] == '7' && color == 'black'
  end

  private

  def pawn?(sq_contents)
    return true if sq_contents.class == Pawn
    false
  end

  def opponent_pawn?(sq_contents)
    return false unless pawn?(sq_contents)
    return false unless my_opponent?(sq_contents)
    true
  end
end