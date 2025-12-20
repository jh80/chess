# frozen_string_literal: true

require_relative '../lib/game'

describe Game do
  describe '#play' do
    subject(:game_play) {described_class.new}
    let(:player1) {instance_double(Player, color: 'white')}
    let(:player2) {instance_double(Player, color: 'black')}
    let(:board) {instance_double(Board)}
    before do
      allow(Player).to receive(:new).with('White', 'white').and_return(player1)
      allow(Player).to receive(:new).with('Black', 'black').and_return(player2)
      allow(Board).to receive(:new).and_return(board)
    end
    context 'when white is in mate after black takes 4 turns' do
      before do
        allow(board).to receive(:print_board)
        allow(board).to receive(:mate?).with(player1.color).and_return(false, false, false, true)
        allow(board).to receive(:mate?).with(player2.color).and_return(false)
        allow(player1).to receive(:take_turn).with(board)
        allow(player2).to receive(:take_turn).with(board)
        allow(game_play).to receive(:puts)
      end
      it 'stops looping' do
        expect(board).to receive(:mate?).with(player1.color).exactly(4).times
        game_play.play
      end
    end
  end
end