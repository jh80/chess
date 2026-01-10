# frozen_string_literal: true

require_relative './board'
require_relative './player'
require_relative './filtered_board'
require 'yaml'

class Game
  attr_reader :messages, :players
  def initialize(board = Board.new, players = [Player.new('White', 'white'), Player.new('Black', 'black')], current_player = players[0])
    @board = board
    @players = players
    @current_player = current_player
    @messages = { 
      introduction: <<~HEREDOC,
      Time for some chess!
      White goes first. 
      Enter your moves using coordinates for the piece you want to move
      and coordinates for the space you want to move it to.
      for example if you want to move your pawn in a2 to a3 enter: a2 a3
      
      Let's play!
      HEREDOC
      in_check: 'You have been put in check!'
    }
    give_opponents
  end

  def play
    puts messages[:introduction]
    save = false
    save = catch(:save) do
      in_stalemate = false
      in_checkmate = catch(:checkmate) do
        in_stalemate = catch(:stalemate) do
          loop do
            run_turn
            next_player
          end
        end
        in_checkmate = false
      end
      print_end_game_messages(in_checkmate, in_stalemate)
      save = false
    end
    if save
      save_game
    end
  end

  # To load saved game
  def self.from_yaml_hash(string)
    data = YAML.load(string, aliases: true, permitted_classes: [
      Board, Symbol, Pawn, Piece, Rook, Knight,
      King, Queen, Bishop, Player
    ])
    load_data(data[:board], data[:players], data[:current_player])
  end
  
  def self.load_data(board, players, current_player)
    game = new(board, players, current_player)
    game
  end

  private 
  def run_turn
    @board.print_board
    test_for_game_over(@current_player)
    @current_player.take_turn(@board)
  end

  def next_player
    @current_player = @current_player == @players[0] ? players[1] : players[0] 
  end

  def test_for_game_over(player)
    if @board.in_check?(player.color)
      throw(:checkmate, player) if @board.mate?(player.color)
      puts @messages[:in_check]
    else
      throw(:stalemate, player) if @board.mate?(player.color)
    end
  end

  def winner(player_in_mate)
    return players[1] if player_in_mate == players[0]
    return players[0] if player_in_mate == players[1]
  end

  def print_end_game_messages(in_checkmate, in_stalemate)
    if in_checkmate
      winner = winner(in_checkmate)
      puts "#{in_checkmate.name} is in checkmate."
      puts "#{winner.name} has won! The game is over"
    else
      puts "#{in_stalemate.name} cannot make any legal moves"
      puts "It is a stalemate, and the game is a draw"
    end
  end

  def give_opponents
    @players[0].opponent = @players[1]
    @players[1].opponent = @players[0]
  end

  # To save a game
  def make_game_file(file_name)
    Dir.mkdir('saved_games') unless Dir.exist?('saved_games')

    filename = "saved_games/#{file_name}.yaml"

    File.open(filename, 'w') do |file|
      file.puts to_yaml_hash
    end
  end

  def to_yaml_hash
    YAML.dump(
      {
        board: @board,
        players: @players,
        current_player: @current_player
      })
  end

  def save_game
    puts "What would you like to name the save?"
    file_name = gets.chop
    make_game_file(file_name)
  end
end