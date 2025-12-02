# frozen_string_literal: true

require_relative '../lib/knight'

describe Knight do
  describe '#find_moves' do
    let(:board_moves) {instance_double(Board)}
    before do
      allow(board_moves).to receive(:sq).and_return(' ')
    end
    context 'when knight is black' do
      context 'when knight is one sq from edge of board' do
        subject(:b_knight_edge) { described_class.new('g4', 'black')}
        context 'when 1 legal move has own color, one has opponent and the rest are open' do
          let(:f2_w_pawn) { instance_double(Pawn, color: 'white') }
          let(:e5_b_pawn) { instance_double(Pawn, color: 'black') }
          it 'returns an array with coords of all 3, 2 and 2, 3 sqs except the one with own color' do
            allow(board_moves).to receive(:sq).with('f3').and_return(f2_w_pawn)
            allow(board_moves).to receive(:sq).with('e5').and_return(e5_b_pawn)

            expect(b_knight_edge.find_moves(board_moves)).to contain_exactly('f2', 'e3', 'f6', 'h6', 'h2')
          end
        end
      end
    end
  end
end