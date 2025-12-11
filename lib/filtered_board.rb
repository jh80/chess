# frozen_string_literal: true

require_relative './board'

class FilteredBoard
  def initialize(board, move_from_coords, move_to_coords)
    @override_from = move_from_coords
    @override_from_val = ' '
    @override_to = move_to_coords
    @override_to_val = board.sq(move_from_coords)
    @board = board
    @filtered_in_play_opponents = filter_opponents_in_play(move_from_coords, move_to_coords)
  end

  def sq(coords)
    return @override_from_val if @override_from == coords
    return @override_to_val if @override_to == coords
    @board.sq(coords)
  end

  def filter_opponents_in_play(move_from_coords, move_to_coords)
    mover_color = mover_color(move_from_coords)
    in_play_opponents = 'black' == mover_color ? @board.in_play_white : @board.in_play_black
    in_play_opponents.select do |opponent_piece|
      opponent_piece.location != move_to_coords
    end
  end

  private
  def mover_color(mover_coords)
    @board.sq(mover_coords).color
  end
end