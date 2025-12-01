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
    directions = [north(1), ne_diag(1), nw_diag(1), east(1), west(1), se_diag(1), sw_diag(1), south(1)]
    # for each direction, add the resulting move if it is legal
    directions.reduce([]) do |moves, directional_coords| 
      moves << directional_coords if legal_move?(board, directional_coords)
      moves
    end
  end

  private
  # Does not distinguish between opponent sq and open sq
  def legal_move?(board, sq_coords)
    return false unless sq_coords
    sq_contents = board.sq(sq_coords)
    return sq_coords unless my_color?(sq_contents)
  end
end
