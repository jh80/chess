# frozen_string_literal: true

require_relative './board'

class FilteredBoard
  attr_reader :king
  def initialize(board, move_from_coords, move_to_coords)
    @override_from = move_from_coords
    @override_from_val = ' '
    @override_to = move_to_coords
    @override_to_val = board.sq(move_from_coords)
    @board = board
    @filtered_in_play_opponents = filter_opponents_in_play(move_from_coords, move_to_coords)
    @king = set_king
  end

  def sq(coords)
    return @override_from_val if @override_from == coords
    return @override_to_val if @override_to == coords
    @board.sq(coords)
  end

  # Possibly redundant with in_play_black and in_play_white
  def filter_opponents_in_play(move_from_coords, move_to_coords)
    mover_color = mover_color(move_from_coords)
    in_play_opponents = 'black' == mover_color ? @board.in_play_white : @board.in_play_black
    in_play_opponents.select do |opponent_piece|
      opponent_piece.location != move_to_coords
    end
  end
 
  # If black piece was theo moved,
  # listed in_play_black object will not reflect location change
  def in_play_black
    taken = @board.sq(@override_to)
    if taken != ' ' && taken.color == 'black'
      @board.in_play_black - [taken]
    else
      @board.in_play_black
    end
  end

  def in_play_white
    taken = @board.sq(@override_to)
    if taken != ' ' && taken.color == 'white'
      @board.in_play_white - [taken]
    else
      @board.in_play_white
    end
  end

  def set_king
    if @override_to_val.class == King
      moved_color = @override_to_val.color
      other_color = moved_color == 'black' ? 'white' : 'black'
      moved_king = King.new(@override_to, moved_color)
      other_king = @board.king[other_color]
      {moved_color => moved_king, other_color => other_king}
    else
      @board.king
    end
  end

  private
  def mover_color(mover_coords)
    @board.sq(mover_coords).color
  end
end