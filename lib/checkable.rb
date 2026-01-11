# frozen_string_literal: true

module Checkable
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
end