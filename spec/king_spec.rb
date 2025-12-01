# frozen_string_literal: true

require_relative '../lib/king'

describe King do
  describe '#find_moves' do
    let(:board_moves) {instance_double(Board)}
    before do
      allow(board_moves).to receive(:sq).and_return(' ')
    end
    context 'when king is black' do
      context 'when king is on edge, but other wise open' do
        subject(:e8_b_king) {described_class.new('e8', 'black')}
        it 'returns array with coords of L, R, UL, UR, and U sqs' do
          expect(e8_b_king.find_moves(board_moves)).to contain_exactly('d8', 'd7', 'f7', 'f8', 'e7' )
        end
      end
      context 'when king is completely surrounded' do
        
      end
      context 'when UL open, U black, UR black, R open, DR open, D white, DL white, L white' do
        
      end
    end
    context 'when king is white' do
      
    end
  end
end