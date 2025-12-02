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
    moves = []
    moves << nw_diag(1, location, 2) if available_to_me?(board, nw_diag(1, location, 2))
    moves << nw_diag(2, location, 1) if available_to_me?(board, nw_diag(2, location, 1))
    moves << ne_diag(1, location, 2) if available_to_me?(board, ne_diag(1, location, 2))
    moves << ne_diag(2, location, 1) if available_to_me?(board, ne_diag(2, location, 1))
    moves << sw_diag(1, location, 2) if available_to_me?(board, sw_diag(1, location, 2))
    moves << sw_diag(2, location, 1) if available_to_me?(board, sw_diag(2, location, 1))
    moves << se_diag(1, location, 2) if available_to_me?(board, se_diag(1, location, 2))
    moves << se_diag(2, location, 1) if available_to_me?(board, se_diag(2, location, 1))
    moves
  end
end