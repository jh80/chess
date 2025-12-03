# frozen_string_literal: true

require_relative './piece'
require_relative './board'

class Knight < Piece
  attr_reader :icon, :color
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♞' : '♘'
  end

  def find_moves(board)
    directions = [
      nw_diag(1, location, 2), nw_diag(2, location, 1), ne_diag(1, location, 2), ne_diag(2, location, 1), 
      sw_diag(1, location, 2), sw_diag(2, location, 1), se_diag(1, location, 2), se_diag(2, location, 1)
    ]
    # for each direction, add the resulting move if it is exists/not holding same player's piece
    directions.reduce([]) do |moves, directional_coords|
      moves << directional_coords if available_to_me?(board, directional_coords)
      moves
    end
  end
end