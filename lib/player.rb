# frozen_string_literal: true

class Player
  attr_reader :color, :name
  def initialize(name, color)
    @color = color
    @name = name
  end

  def take_turn(board)
    loop do
      move = board.get_move(self)
      break if board.execute_move(move, self)      
    end
  end
end