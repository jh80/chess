# frozen_string_literal: true
require 'pry-byebug'

require_relative './piece'
require_relative './board'

class Rook < Piece
  attr_reader :icon, :color
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♜' : '♖'
  end

  def find_moves(board)
    search_up_column(board)
  end

  private

  def search_up_column(board)
    moves = []
    steps = 1
    loop do
      sq_coords = up(steps)
      break unless on_board?(sq_coords)
      sq_contents = board.sq(sq_coords)
      if open?(sq_contents)
        moves << sq_coords
        steps += 1
      elsif my_opponent?(sq_contents)
        moves << sq_coords
        break
      else
        break
      end
    end
    moves
  end
end