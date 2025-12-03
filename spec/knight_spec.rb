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
      context 'when knight is in middle section of board' do
        subject(:b_knight_middle) {described_class.new('e5', 'black')}
        context 'when moves 1, 2, 5, 6 are open, 3 & 8 are white, 4 & 7 are black (knight moves assigned numbers clockwise)' do
          let(:g4_w_pawn) { instance_double(Pawn, color: 'white') }
          let(:f3_b_pawn) { instance_double(Pawn, color: 'black') }
          let(:d7_w_pawn) { instance_double(Pawn, color: 'white') }
          let(:c6_b_pawn) { instance_double(Pawn, color: 'black') }
          it 'returns an array with coordinates to 1, 2, 3, 5, 6, 8' do
            allow(board_moves).to receive(:sq).with('g4').and_return(g4_w_pawn)
            allow(board_moves).to receive(:sq).with('f3').and_return(f3_b_pawn)
            allow(board_moves).to receive(:sq).with('d7').and_return(d7_w_pawn)
            allow(board_moves).to receive(:sq).with('c6').and_return(c6_b_pawn)
            
            expect(b_knight_middle.find_moves(board_moves)).to contain_exactly('f7', 'g6', 'g4', 'd3', 'c4', 'd7')
          end
        end
      end
    end
    context 'when knight is white' do
      context 'when knight is one sq from edge of board' do
        subject(:w_knight_edge) { described_class.new('g4', 'white')}
        context 'when 1 legal move has own color, one has opponent and the rest are open' do
          let(:f2_w_pawn) { instance_double(Pawn, color: 'white') }
          let(:e5_b_pawn) { instance_double(Pawn, color: 'black') }
          it 'returns an array with coords of all 3, 2 and 2, 3 sqs except the one with own color' do
            allow(board_moves).to receive(:sq).with('f2').and_return(f2_w_pawn)
            allow(board_moves).to receive(:sq).with('e5').and_return(e5_b_pawn)

            expect(w_knight_edge.find_moves(board_moves)).to contain_exactly('e5', 'e3', 'f6', 'h6', 'h2')
          end
        end
      end
      context 'when knight is in middle section of board' do
        subject(:w_knight_middle) {described_class.new('e5', 'white')}
        context 'when moves 1, 2, 5, 6 are open, 3 & 8 are white, 4 & 7 are black (knight moves assigned numbers clockwise)' do
          let(:g4_w_pawn) { instance_double(Pawn, color: 'white') }
          let(:f3_b_pawn) { instance_double(Pawn, color: 'black') }
          let(:d7_w_pawn) { instance_double(Pawn, color: 'white') }
          let(:c6_b_pawn) { instance_double(Pawn, color: 'black') }
          it 'returns an array with coordinates to 1, 2, 4, 5, 6, 7' do
            allow(board_moves).to receive(:sq).with('g4').and_return(g4_w_pawn)
            allow(board_moves).to receive(:sq).with('f3').and_return(f3_b_pawn)
            allow(board_moves).to receive(:sq).with('d7').and_return(d7_w_pawn)
            allow(board_moves).to receive(:sq).with('c6').and_return(c6_b_pawn)
            
            expect(w_knight_middle.find_moves(board_moves)).to contain_exactly('f7', 'g6', 'f3', 'd3', 'c4', 'c6')
          end
        end
      end
    end
  end
end