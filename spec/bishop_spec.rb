# frozen_string_literal: true

require_relative '../lib/bishop'

describe Bishop do
  
  describe '#find_move_type' do
    subject(:bishop_legality) {described_class.new('f3', 'white')}
    let(:board_legality) {instance_double(Board)}
    before do
      allow(bishop_legality).to receive(:find_moves).and_return(['e4', 'd5', 'c5', 'b7', 'g4', 'h5', 'g2'])
    end
    context 'when purposed move is legal' do
      it 'returns true' do
        legal_move = 'd5'
        expect(bishop_legality.find_move_type(legal_move, board_legality)).to be :standard
      end
    end
    context 'when purposed move is not allowed' do
      it 'returns false' do
        illegal_move = 'f4'
        expect(bishop_legality.find_move_type(illegal_move, board_legality)).to be false
      end
    end
  end
  describe '#find_moves' do
    subject(:board_moves) {instance_double(Board)}
    before do
      allow(board_moves).to receive(:sq).and_return(' ')
    end
    context 'when bishop is black' do
      subject(:b_bishop) {described_class.new('d4', 'black')}
      context 'when UL diag has white 1 away, UR open, DL black 4 away, DR white 2 away' do
        let(:e3_w_knight) {instance_double(Knight, color: 'white')}
        let(:b6_w_queen) {instance_double(Queen, color: 'white')}
        let(:h8_b_knight) {instance_double(Knight, color: 'black')}
        it 'returns an array with coords to 1 UL sq, 3 UR sqs, 3 DL sqs, 2 DR sqs' do
          allow(board_moves).to receive(:sq).with('e3').and_return(e3_w_knight)
          allow(board_moves).to receive(:sq).with('b6').and_return(b6_w_queen)
          allow(board_moves).to receive(:sq).with('h8').and_return(h8_b_knight)

          expect(b_bishop.find_moves(board_moves)).to contain_exactly('e3', 'a1', 'b2', 'c3', 'b6', 'c5', 'e5', 'f6', 'g7')
        end
      end
      context 'when UL diag has black 3 away, UR white 2 away, DR open, DL white 3 away' do
        let(:g1_b_knight) {instance_double(Knight, color: 'black')}
        let(:b2_w_knight) {instance_double(Knight, color: 'white')}
        let(:g7_w_queen) {instance_double(Queen, color: 'white')}
        it 'returns an array with coords to 2 UL sqs, 2 UR sqs, 3 DR sqs, 3 DL sqs' do
          allow(board_moves).to receive(:sq).with('b2').and_return(b2_w_knight)
          allow(board_moves).to receive(:sq).with('g7').and_return(g7_w_queen)
          allow(board_moves).to receive(:sq).with('g1').and_return(g1_b_knight)

          expect(b_bishop.find_moves(board_moves)).to contain_exactly('e3', 'f2', 'b2', 'c3', 'a7', 'b6', 'c5', 'e5', 'f6', 'g7')          
        end
      end
    end
    context 'when bishop is white' do
      subject(:w_bishop) {described_class.new('d4', 'white')}
      context 'when DR diag has white 1 away, DL open, UR black 4 away, UL white 2 away' do
        let(:e3_w_knight) {instance_double(Knight, color: 'white')}
        let(:b6_w_queen) {instance_double(Queen, color: 'white')}
        let(:h8_b_knight) {instance_double(Knight, color: 'black')}
        it 'returns an array with coords to 1 UL sq, 3 UR sqs, 3 DL sqs, 2 DR sqs' do
          allow(board_moves).to receive(:sq).with('e3').and_return(e3_w_knight)
          allow(board_moves).to receive(:sq).with('b6').and_return(b6_w_queen)
          allow(board_moves).to receive(:sq).with('h8').and_return(h8_b_knight)

          expect(w_bishop.find_moves(board_moves)).to contain_exactly('a1', 'b2', 'c3', 'c5', 'e5', 'f6', 'g7', 'h8')
        end
      end
    end
  end
end