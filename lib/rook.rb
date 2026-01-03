# frozen_string_literal: true
require 'pry-byebug'

require_relative './piece'
require_relative './board'

class Rook < Piece
  attr_reader :icon, :color, :has_moved
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♜' : '♖'
  end

  def find_moves(board)
    traverse_orthogonally_for_moves(board)
  end
end