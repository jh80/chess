# frozen_string_literal: true

require_relative './board'
require_relative './player'
require_relative './filtered_board'

class Game
  attr_reader :messages, :players
  def initialize
    @board = Board.new()
    @players = [Player.new('White', 'white'), Player.new('Black', 'black')]
    @messages = { 
      introduction: <<~HEREDOC,
      Time for some chess!
      White goes first. 
      Enter your moves using coordinates for the piece you want to move
      and coordinates for the space you want to move it to.
      for example if you want to move your pawn in a2 to a3 enter: a2 a3
      
      Let's play!
      HEREDOC
    }
    give_opponents
  end

  def play
    puts messages[:introduction]
    in_mate = catch(:game_over) do 
      loop do
        for player in @players
          @board.print_board
          throw(:game_over, player) if @board.mate?(player.color)
          player.take_turn(@board)
        end
      end
    end
    print_end_game_messages(in_mate)
  end
end

private 

def winner(player_in_mate)
  return players[1] if player_in_mate == players[0]
  return players[0] if player_in_mate == players[1]
end

def print_end_game_messages(in_mate)
  winner = winner(in_mate)
  puts "The game is over. #{in_mate.name} cannot make any legal moves."
  puts "If they are in check, then #{winner.name} has won! Otherwise is is a stalemate"
end

def give_opponents
  @players[0].opponent = @players[1]
  @players[1].opponent = @players[0]
end