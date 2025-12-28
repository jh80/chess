# frozen_string_literal: true

require_relative '../lib/game'

describe Game do
  describe '#play' do
    subject(:game_play) {described_class.new}
    let(:player1) {instance_double(Player, color: 'white', name: 'White')}
    let(:player2) {instance_double(Player, color: 'black', name: 'Black')}
    let(:board) {instance_double(Board)}
    before do
      allow(Player).to receive(:new).with('White', 'white').and_return(player1)
      allow(Player).to receive(:new).with('Black', 'black').and_return(player2)
      allow(Board).to receive(:new).and_return(board)
      allow(player1).to receive(:opponent=)
      allow(player2).to receive(:opponent=)
    end
    context 'when white is in mate after 4 mate checks with "white"' do
      before do
        allow(board).to receive(:print_board)
        allow(board).to receive(:mate?).with(player1.color).and_return(false, false, false, true)
        allow(board).to receive(:mate?).with(player2.color).and_return(false)
        allow(player1).to receive(:take_turn).with(board)
        allow(player2).to receive(:take_turn).with(board)
        allow(game_play).to receive(:puts)
        allow(game_play).to receive(:puts).with(game_play.messages[:game_over])
        allow(game_play).to receive(:messages).and_return({game_over: 'message'})
      end
      it 'stops looping' do
        expect(board).to receive(:mate?).with(player1.color).exactly(4).times
        game_play.play
      end
      it 'puts game over message' do
        expect(game_play).to receive(:print_end_game_messages).with(player1)
        game_play.play
      end
    end
  end
end