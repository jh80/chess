# frozen_string_literal: true

require_relative './board'

class FilteredBoard
  def initialize(board, move_from_coords, move_to_coords)
    @override_from = move_from_coords
    @override_from_val = ' '
    @override_to = move_to_coords
    @override_to_val = board.sq(move_from_coords)
    @board = board
  end

  def sq(coords)
    return @override_from_val if @override_from == coords
    return @override_to_val if @override_to == coords
    @board.sq(coords)
  end
end