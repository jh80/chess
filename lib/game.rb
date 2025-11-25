# frozen_string_literal: true

require_relative './board'
require_relative './player'

class Game
  def initialize
    @board = Board.new()
    @players = [Player.new('Player 1', 'white'), Player.new('Player 2', 'black')]
  end
end