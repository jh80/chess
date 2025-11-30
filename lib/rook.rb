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
    up_moves = traverse_for_moves(board) { |steps| up(steps)}
    down_moves = traverse_for_moves(board) { |steps| down(steps)}
    left_moves = traverse_for_moves(board) { |steps| left(steps)}
    right_moves = traverse_for_moves(board) { |steps| right(steps)}
    up_moves + down_moves + left_moves + right_moves
  end
end