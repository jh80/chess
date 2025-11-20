# frozen_string_literal: true

class Board
  def initialize
    @squares = { 
    'a' => {'1' => '♖', '2' => '♙', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => '♟', '8' => '♜'},
    'b' => {'1' => '♘', '2' => '♙', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => '♟', '8' => '♞'},
    'c' => {'1' => '♗', '2' => '♙', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => '♟', '8' => '♝'},
    'd' => {'1' => '♕', '2' => '♙', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => '♟', '8' => '♛'},
    'e' => {'1' => '♔', '2' => '♙', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => '♟', '8' => '♚'},
    'f' => {'1' => '♗', '2' => '♙', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => '♟', '8' => '♝'},
    'g' => {'1' => '♘', '2' => '♙', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => '♟', '8' => '♞'},
    'h' => {'1' => '♖', '2' => '♙', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => '♟', '8' => '♜'},
    }
    @messages = { enter_move_message: 'What move do you want to make?
      Enter the coordinates of the piece you want to move and the square you want to move it to in the: a2, a4 format.'}
  end

  def get_move
    puts @messages[:enter_move_message]
    gets.chomp.split(' ')
  end

  def execute_move(move, player)
    
  end
  
  def print_board
    print_top
    for y in (1..8).reverse_each do
      print_row(y)
    end
    print_col_letters
    puts
  end

  private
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


