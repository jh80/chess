# frozen_string_literal: true

require_relative './lib/game'
require_relative './lib/saveable'

class Chess 
  include Saveable

  def initialize
    @game = get_game
  end

  def start_game
    @game.play
  end
end

chess = Chess.new
chess.start_game
