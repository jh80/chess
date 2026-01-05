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
    # for each direction, add the resulting move if it is exists/not holding same player's piece
    directions.reduce([]) do |moves, directional_coords| 
      moves << directional_coords if available_to_me?(board, directional_coords)
      moves
    end
  end

  def find_move_type(move_to, board)
    return :standard if find_standard_moves(board).include?(move_to)
    return :castle if viable_castle?(move_to, board)
    return false
  end

  # Gets theoretical rook coords for a king that has not moved
  def get_rook_coords(move_to)
    col = location > move_to ? 'a' : 'h'
    row = color == 'black' ? '8' : '1'
    col+row.to_s
  end

  private
  def find_standard_moves(board)
    directions = [north(1), ne_diag(1), nw_diag(1), east(1), west(1), se_diag(1), sw_diag(1), south(1)]
    # for each direction, add the resulting move if it is exists/not holding same player's piece
    directions.reduce([]) do |moves, directional_coords| 
      moves << directional_coords if available_to_me?(board, directional_coords)
      moves
    end
  end

  def viable_castle?(move_to, board)
    return false unless @has_moved == false
    long_castle = west(2)
    short_castle = east(2)
    return false unless move_to == long_castle || move_to == short_castle
    rook_coords = get_rook_coords(move_to)
    return false unless contains_castling_rook?(rook_coords, board)
    return false unless rank_path_clear?(rook_coords, location, board)
    return false if board.in_check?(color)
    return false if moving_over_check?(move_to, board)
    return true
  end

  # Castling helper functions
  
    # Assumes rook_coords and king_coords are not the same
    # Demands rook_coords and king_coords be on same rank
  def rank_path_clear?(rook_coords, king_coords, board)
    return false unless rook_coords[1] == king_coords[1]
    row = rook_coords[1]
    small_col = rook_coords < king_coords ? rook_coords[0] : king_coords[0] 
    big_col = rook_coords > king_coords ? rook_coords[0] : king_coords[0]
    all_sqs_between_clear(row, small_col, big_col, board)
  end

  def all_sqs_between_clear(row, small_col, big_col, board)
    for col in (small_col.next)...big_col
      sq_contents = board.sq(col+row)
      return false unless open?(sq_contents)
    end
    true
  end

  # Uses if the piece has moved to also mean it is the kings rook
  def contains_castling_rook?(sq_coords, board)
    contents = board.sq(sq_coords)
    return false if contents == ' '
    return false if contents.has_moved
    return true
  end

  def moving_over_check?(move_to, board)
    step = location < move_to ? 1 : -1
    board_with_mid_move = FilteredBoard.new(board, location, east(step), :standard)
    board.in_check?(color, board_with_mid_move)
  end
end