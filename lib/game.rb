# frozen_string_literal: true

require_relative './board'
require_relative './player'
require_relative './filtered_board'

class Game
  attr_reader :messages
  def initialize
    @board = Board.new()
    @players = [Player.new('White', 'white'), Player.new('Black', 'black')]
    @messages = { introduction: <<~HEREDOC
      Time for some chess!
      White goes first. 
      Enter your moves using coordinates for the piece you want to move
      and coordinates for the space you want to move it to.
      for example if you want to move your pawn in a2 to a3 enter: a2 a3
      
      Let's play!
    HEREDOC
    }
  end

  def play
    puts messages[:introduction]
    catch (:game_over) do 
      loop do
        for player in @players
          throw :game_over if @board.mate?(player.color)
          @board.print_board
          player.take_turn(@board)
        end
      end
    end
  end
end