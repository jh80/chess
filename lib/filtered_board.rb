# frozen_string_literal: true

require_relative './board'
require_relative './checkable'

class FilteredBoard
  include Checkable
  attr_reader :king, :in_play
  def initialize(board, move_from_coords, move_to_coords, move_type)
    @override_from = move_from_coords
    @override_from_val = ' '
    @override_to = move_to_coords
    @override_to_val = board.sq(move_from_coords)
    @board = board
    @king = set_king
    @in_play = set_in_play(move_type)
    @third_override = :no_third
    @third_override_val = :no_third_val
    set_up_for_third_overr(move_type)
  end

  def sq(coords)
    return @override_from_val if @override_from == coords
    return @override_to_val if @override_to == coords
    return @third_override_val if @third_override == coords
    @board.sq(coords)
  end

  def set_in_play(move_type)
    case move_type
    when :standard
      set_in_play_standard
    when :dbl
      set_in_play_standard
    when :promotion
      set_in_play_standard
    when :enp
      set_in_play_enp
    when :castle
      set_in_play_standard
    end
  end

  def set_in_play_standard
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

  def set_up_for_third_overr(move_type)
    case move_type
    when :standard
      return
    when :enp
      set_third_overr_enp
      set_third_overr_val_enp
    when :castle
      return
    end
  end

  def set_third_overr_enp
    moving_pawn = @override_to_val
    @third_override = moving_pawn.enp[:take]
  end

  def set_third_overr_val_enp
    @third_override_val = ' '
  end

  def set_in_play_enp
    taken_enp_pawn = find_taken_pawn_enp
    taken_color = taken_enp_pawn.color
    other_color = 'black' == taken_color ? 'white' : 'black'
    in_play_minus_taken = @board.in_play[taken_color] - [taken_enp_pawn]
    { taken_color => in_play_minus_taken, other_color => @board.in_play[other_color] }
  end
  
  # Assumes use only in enp move types
  def find_taken_pawn_enp
    moving_pawn = @override_to_val
    take_coords = moving_pawn.enp[:take]
    @board.sq(take_coords)
  end
end