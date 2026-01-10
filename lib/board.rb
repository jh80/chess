# frozen_string_literal: true

require 'pry-byebug'

require_relative './king'
require_relative './queen'
require_relative './bishop'
require_relative './rook'
require_relative './knight'
require_relative './pawn'
require_relative './player'
require_relative './filtered_board'

class Board
  attr_reader :squares, :king
  attr_accessor :in_play
  def initialize
    @in_play = { 'black' => [], 'white' => []}
    @squares = { 
    'a' => {'1' => track_in_play(Rook.new('a1', 'white')), '2' => track_in_play(Pawn.new('a2', 'white')), '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => track_in_play(Pawn.new('a7', 'black')), '8' => track_in_play(Rook.new('a8', 'black'))},
    'b' => {'1' => track_in_play(Knight.new('b1', 'white')), '2' => track_in_play(Pawn.new('b2', 'white')), '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => track_in_play(Pawn.new('b7', 'black')), '8' => track_in_play(Knight.new('b8', 'black'))},
    'c' => {'1' => track_in_play(Bishop.new('c1', 'white')), '2' => track_in_play(Pawn.new('c2', 'white')), '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => track_in_play(Pawn.new('c7', 'black')), '8' => track_in_play(Bishop.new('c8', 'black'))},
    'd' => {'1' => track_in_play(Queen.new('d1', 'white')), '2' => track_in_play(Pawn.new('d2', 'white')), '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => track_in_play(Pawn.new('d7', 'black')), '8' => track_in_play(Queen.new('d8', 'black'))},
    'e' => {'1' => track_in_play(King.new('e1', 'white')), '2' => track_in_play(Pawn.new('e2', 'white')), '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => track_in_play(Pawn.new('e7', 'black')), '8' => track_in_play(King.new('e8', 'black'))},
    'f' => {'1' => track_in_play(Bishop.new('f1', 'white')), '2' => track_in_play(Pawn.new('f2', 'white')), '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => track_in_play(Pawn.new('f7', 'black')), '8' => track_in_play(Bishop.new('f8', 'black'))},
    'g' => {'1' => track_in_play(Knight.new('g1', 'white')), '2' => track_in_play(Pawn.new('g2', 'white')), '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => track_in_play(Pawn.new('g7', 'black')), '8' => track_in_play(Knight.new('g8', 'black'))},
    'h' => {'1' => track_in_play(Rook.new('h1', 'white')), '2' => track_in_play(Pawn.new('h2', 'white')), '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' =>  track_in_play(Pawn.new('h7', 'black')), '8' => track_in_play(Rook.new('h8', 'black'))},
    }
    @messages = { 
      turn_prompt: ' to move, enter your move:',
      pawn_promotion: <<~HEREDOC,
      Congratulations! You have a pawn to promote! What would you like them promoted to?
      Type:
      Q to promote to Queen
      K to promote to Knight
      R to promote to Rook
      B to promote to Bishop
      HEREDOC
      invalid_promotion: 'That is not an option. Choose Q , K , R , or B'
    }
    @king = {'black' => @squares['e']['8'], 'white' => @squares['e']['1']}
  end

  def get_move(player)
    puts player.name + @messages[:turn_prompt]
    move = gets.chomp
    return move if move == 'save'
    move.split(' ')
  end

  def execute_move(move, player)
    return :improper_format unless move.length == 2
    return :not_on_board unless sqs_exist_on_board?(move)
    move_from = move[0].downcase
    move_to = move[1].downcase
    
    # Check that player is moving their own a piece to a non-self-occupied space
    return :not_your_piece unless holds_players_piece?(move_from, player)
    return :no_taking_your_piece if holds_players_piece?(move_to, player)

    # Check that this is a move available to this piece
    move_type = sq(move_from).find_move_type(move_to, self)
    return :move_not_accessible_to_piece unless move_type
    board_with_move = FilteredBoard.new(self, move_from, move_to, move_type)
    return :would_put_mover_in_check if in_check?(player.color, board_with_move)
    update_for(move_type, move_from, move_to, player)

    return 0
  end
  
  def print_board
    print_top
    for y in (1..8).reverse_each do
      print_row(y)
    end
    print_col_letters
    puts
  end

  def sq(location)
    return false if location == false
    squares[location[0]][location[1]]
  end

  def in_check?(player_color, mock_board = false)
    board = mock_board ? mock_board : self
    opponent_color = 'black' == player_color ? 'white' : 'black'
    board.in_play[opponent_color].each do |opponent_piece|
      moves = opponent_piece.find_moves(board)
      moves.each do |move|
        return true if move == board.king[player_color].location
      end
    end
    false
  end

  # Used to determine is a player can make any legal moves
  # A true result can mean checkmate or stalemate
  def mate?(player_color)
    in_play[player_color].each do |piece|
      moves = piece.find_moves(self)
      move_from = piece.location
      moves.each do |move_to|
        move_type = piece.find_move_type(move_to, self)
        mock_board = FilteredBoard.new(self, move_from, move_to, move_type)
        return false unless in_check?(player_color, mock_board)
      end
    end
    true
  end

  private
  # Helper functions for update_for
  def update_for(move_type, move_from, move_to, player)
    case move_type
    when :standard
      update_for_move(move_from, move_to)
    when :dbl
      update_for_dbl(move_from, move_to, player)
    when :promotion
      update_for_promotion(move_from, move_to)
    when :enp
      update_for_enp(move_from, move_to)
    when :castle
      update_for_castle(move_from, move_to)
    end
  end
  #   This function assumes the move_from space has pawn
  #   of the player whose turn it is
  def update_for_dbl(move_from, move_to, player)
    moving_pawn = sq(move_from)
    
    # mark_enp_pawns is responsible to marking pawns, and reporting what pawns were marked
    enp_pawns_marked = moving_pawn.mark_enp_pawns(move_to, self)
    opponent = player.opponent
    opponent.enp_pawns = enp_pawns_marked unless enp_pawns_marked.empty?

    update_for_move(move_from, move_to)
  end

  def update_for_promotion(move_from, move_to)
    old_pawn = sq(move_from)
    promo_type = get_promo_type
    promoted_piece = create_promoted_piece(promo_type, move_to, old_pawn.color)
    update_for_move(move_from, move_to)
    @squares[move_to[0]][move_to[1]] = promoted_piece
    in_play[old_pawn.color] << promoted_piece
    in_play[old_pawn.color] = in_play[old_pawn.color] - [old_pawn]
  end

  def create_promoted_piece(promo_type, move_to, old_pawn_color)
    case promo_type
    when 'Q'
      promoted_piece = Queen.new(move_to, old_pawn_color)
    when 'K'
      promoted_piece = Knight.new(move_to, old_pawn_color)
    when 'R'
      promoted_piece = Rook.new(move_to, old_pawn_color)
    when 'B'
      promoted_piece = Bishop.new(move_to, old_pawn_color)
    end
    promoted_piece.has_moved = true
    promoted_piece
  end

  def get_promo_type
    puts @messages[:pawn_promotion]
    options = ['Q', 'K', 'R', 'B']
    promote_type = nil
    loop do
      promote_type = gets.chomp.upcase.strip
      break if options.include?(promote_type)
      puts @messages[:invalid_promotion]
    end
    promote_type
  end

  def update_for_enp(move_from, move_to)
    moving_piece = sq(move_from)
    piece_to_take_coords = moving_piece.enp[:take]
    # update_for_move will untrack piece and change its location var
    # but it will not change the contents of the board
    update_for_move(move_from, move_to, piece_to_take_coords)
    @squares[piece_to_take_coords[0]][piece_to_take_coords[1]] = ' '
  end

  def update_for_castle(move_from, move_to)
    king = sq(move_from)
    rook_coords = king.get_rook_coords(move_to)
    rook_move_to = get_rook_move_to(rook_coords)
    update_for_move(move_from, move_to)
    update_for_move(rook_coords, rook_move_to)
  end

  def get_rook_move_to(rook_coords)
    move_to_row = rook_coords[1]
    move_to_col = rook_coords[0] == 'a' ? 'd' : 'f'
    move_to_col + move_to_row
  end
  
  # Add to in_play variables
  def track_in_play(piece)
    # This method is used to return the created Piece instance and add it to in_play-s
    in_play[piece.color] << piece
    piece
  end

  # Changing values to create move methods
  def update_move_to_sq(move_from, move_to)
    @squares[move_to[0]][move_to[1]] = @squares[move_from[0]][move_from[1]]
  end

  def update_move_from_sq(move_from)
    @squares[move_from[0]][move_from[1]] = ' '
  end

  def update_for_move(move_from, move_to, take_coords = move_to)
    take_piece(take_coords) unless self.sq(take_coords) == ' '
    update_move_to_sq(move_from, move_to)
    update_move_from_sq(move_from)
    # Update moved piece's location
    @squares[move_to[0]][move_to[1]].location = move_to    
  end

  def take_piece(taken_piece_coords)
    piece = sq(taken_piece_coords)
    piece.location = nil
    untrack_out_of_play(piece)
  end

  def untrack_out_of_play(piece)
    in_play[piece.color].delete(piece)
  end
  # Check move can and should happen methods
  def holds_players_piece?(move_from, player)
    return false if @squares[move_from[0]][move_from[1]] == ' '
    return false if @squares[move_from[0]][move_from[1]].color != player.color  
    true
  end

  def sqs_exist_on_board?(move)
    for sq in move 
      return false unless /^[a-h][1-8]$/i.match?(sq)
    end
    true
  end

  # Printing methods
  def print_top
    print '     '
    8.times do
      print '----- ' 
    end
    puts
  end

  def print_row(row)
    y = row.to_s
    print "    |"
    through_row { | x | print '     |'}
    print "\n  #{y} |"
    through_row(y) { | x, y | print "  #{@squares[x][y]}  |" }
    print "\n    |"
    through_row { | x, y | print '_____|'}
    puts
  end

  def print_col_letters
    print "    "
    through_row { | x | print "   #{x}  "}
  end

  def through_row(y = nil)
    for x in ('a'..'h')
      yield(x, y)
    end
  end
end

  #     _____ _____ _____ _____ _____ _____ _____ _____ 
  #    |  ♟  |  ♟  |  ♟  |  ♟  |  ♟  |  ♟  |  ♟  |  ♟  |
  #  8 |_____|_____|_____|_____|_____|_____|_____|_____|
  #    |  ♟  |  ♟  |  ♟  |  ♟  |  ♟  |  ♟  |  ♟  |  ♟  |
  #  7 |_____|_____|_____|_____|_____|_____|_____|_____|
  #    |     |     |     |     |     |     |     |     |
  #  6 |_____|_____|_____|_____|_____|_____|_____|_____|
  #    |     |     |     |     |     |     |     |     |
  #  5 |_____|_____|_____|_____|_____|_____|_____|_____|
  #    |     |     |     |     |     |     |     |     |
  #  4 |_____|_____|_____|_____|_____|_____|_____|_____|
  #    |     |     |     |     |     |     |     |     |
  #  3 |_____|_____|_____|_____|_____|_____|_____|_____|
  #    |     |     |     |     |     |     |     |     |
  #  2 |_____|_____|_____|_____|_____|_____|_____|_____|
  #    |  ♙  |  ♙  |  ♙  |  ♙  |  ♙  |  ♙  |  ♙  |  ♙  |
  #  1 |_____|_____|_____|_____|_____|_____|_____|_____|
  #       a     b     c     d     e     f     g     h
  #       


