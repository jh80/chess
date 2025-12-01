# frozen_string_literal: true

require_relative './piece'
require_relative './board'

class King < Piece
  attr_reader :icon, :color
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♚' : '♔'
  end

  def find_moves(board)
    n_move = check_for_move(board) {north(1)}
    ne_move = check_for_move(board) {ne_diag(1)}
    nw_move = check_for_move(board) {nw_diag(1)}
    e_move = check_for_move(board) {east(1)}
    w_move = check_for_move(board) {west(1)}
    s_move = check_for_move(board) {south(1)}
    se_move = check_for_move(board) {se_diag(1)}
    sw_move = check_for_move(board) {sw_diag(1)}

    n_move + ne_move + nw_move + e_move + w_move + s_move + se_move + sw_move
  end

  private
  
  # Simplified version of traverse_for_moves (doesn't loop, treats opponent sq and open sq the same)
  def check_for_move(board)
    sq_coords = yield()
    return [] unless sq_coords
    sq_contents = board.sq(sq_coords)
    return [sq_coords] unless my_color?(sq_contents)
  end
end
