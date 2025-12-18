# frozen_string_literal: true

require_relative './board'

class FilteredBoard
  attr_reader :king, :in_play
  def initialize(board, move_from_coords, move_to_coords)
    @override_from = move_from_coords
    @override_from_val = ' '
    @override_to = move_to_coords
    @override_to_val = board.sq(move_from_coords)
    @board = board
    @king = set_king
    @in_play = set_in_play
  end

  def sq(coords)
    return @override_from_val if @override_from == coords
    return @override_to_val if @override_to == coords
    @board.sq(coords)
  end

  def set_in_play
    taken = @board.sq(@override_to)
    if taken == ' ' 
      @board.in_play
    else
      other_color = taken.color == 'black' ? 'white' : 'black'
      in_play_minus_taken = @board.in_play[taken.color] - [taken]
      {taken.color => in_play_minus_taken, other_color => @board.in_play[other_color]}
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