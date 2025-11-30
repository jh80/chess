# frozen_string_literal: true

require_relative './piece'
require_relative './board'

class Bishop < Piece
  attr_reader :icon, :color
  attr_accessor :location
  def initialize(location, color)
    super(location, color)
    @icon = color == 'black' ? '♝' : '♗'
  end

  def find_moves(board)
    ul_moves = traverse_for_moves(board) {|steps| ul_diag(steps)}
    ur_moves = traverse_for_moves(board) {|steps| ur_diag(steps)}
    dl_moves = traverse_for_moves(board) {|steps| dl_diag(steps)}
    dr_moves = traverse_for_moves(board) {|steps| dr_diag(steps)}

    ul_moves + ur_moves + dl_moves + dr_moves
  end
end