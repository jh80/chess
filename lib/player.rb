# frozen_string_literal: true

class Player
  def take_turn(board)
    loop do
      move = board.get_move
      break if board.execute_move(move, self)      
    end
  end
end