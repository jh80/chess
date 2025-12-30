# frozen_string_literal: true

class Player
  attr_reader :color, :name
  attr_writer :enp_pawns
  attr_accessor :opponent
  def initialize(name, color)
    @color = color
    @name = name
    @opponent = nil
    @enp_pawns = []
    @messages = { improper_format: <<~HEREDOC,
      You must enter your move in the format: [(move from)xy][space][(move to)xy]
      example: a2 a4
      Try again.
      HEREDOC
      not_on_board: <<~HEREDOC,
      The coordinates you entered don\'t exist on the board.
      x-axis is a-h, y-axis is 1-9.
      Try again.
      HEREDOC
      not_your_piece: <<~HEREDOC,
      You don\'t have a piece in that square.
      The first coordinate you enter should be for your piece you want moved.
      Try again.
      HEREDOC
      no_taking_your_piece: <<~HEREDOC,
      You can\'t move to a spot containing one of your own pieces.
      Try again.
      HEREDOC
      move_not_accessible_to_piece: <<~HEREDOC,
      That is not a legal move for that piece.
      Try again.
      HEREDOC
      would_put_mover_in_check: <<~HEREDOC,
      You are not allowed to move into check.
      Try again.
      HEREDOC
      in_check: 'You have been put in check!'
    }
  end

  def take_turn(board)
    puts @messages[:in_check] if board.in_check?(color)
    loop do
      move = board.get_move(self)
      move_result = board.execute_move(move, self)
      clear_enp_pawns if move_result == 0
      break if move_result == 0
      puts @messages[move_result]
    end
  end

  private

  def clear_enp_pawns
    unless @enp_pawns.empty?
      @enp_pawns.each do |enpp|
        enpp.enp = nil
      end
      @enp_pawns = []
    end
  end
end