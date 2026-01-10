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


def get_game_type
  loop do
    puts "Type: new , to start a new game or type: load to load a previously saved game"
    game_type = gets.chomp
    return game_type if ['new', 'load'].include?(game_type.downcase.strip)
    puts "That is not a valid option"
  end
end
