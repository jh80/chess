# frozen_string_literal: true

require_relative '../lib/filtered_board'

describe FilteredBoard do
  describe '#sq' do
    let(:e2_w_pawn) {instance_double(Pawn, color: 'white', location: 'e2', find_moves: ['e3'])}
    let(:a5_b_pawn) {instance_double(Pawn, color: 'black', location: 'a5', find_moves: ['a4'])}

    let(:board) {instance_double(Board)}
    subject(:filtered_board) {described_class.new(board, 'a5', 'a6')}
    before do
      allow(board).to receive(:sq).with('a5').and_return(a5_b_pawn)
      allow(board).to receive(:sq).with('a6').and_return(' ')
      allow(board).to receive(:sq).with('e2').and_return(e2_w_pawn)
    end
    context 'when looking at from override sq' do
      it 'returns the override value of from override sq' do
        expect(filtered_board.sq('a5')).to eql(' ')
      end      
    end
    context 'when looking at to override sq' do
      it 'returns the override value of to override sq' do
        expect(filtered_board.sq('a6')).to eql(a5_b_pawn)
      end      
    end
    context 'when looking at not an override sq' do
      it 'returns the true value of not override sq' do
        expect(filtered_board.sq('e2')).to eql(e2_w_pawn)
      end
    end
  end
end