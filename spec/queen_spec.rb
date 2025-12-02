# frozen_string_literal: true

require_relative '../lib/queen'

describe Queen do
  describe '#find_moves' do
    let(:board_moves) {instance_double(Board)}
    before do
      allow(board_moves).to receive(:sq).and_return(' ')
    end
    context 'when queen is white' do
      context 'when queen is on corner' do
        subject(:w_queen_corner) {described_class.new('h1', 'white')}
        let(:h2_b_rook) {instance_double(Rook, color: 'black')}
        let(:e4_w_bishop) {instance_double(Bishop, color: 'white')}
        
        it 'returns an array with all sqs to it\'s left, 2 sqs UL, and 1 sq forward' do
          allow(board_moves).to receive(:sq).with('h2').and_return(h2_b_rook)
          allow(board_moves).to receive(:sq).with('e4').and_return(e4_w_bishop)

          expect(w_queen_corner.find_moves(board_moves)).to contain_exactly('a1', 'b1', 'c1', 'd1', 'e1', 'f1', 'g1', 'g2', 'f3', 'h2')
        end
      end
      context 'when queen is in middle of board' do
        subject(:w_queen_middle) {described_class.new('e5', 'white')}
        let(:a5_b_rook) {instance_double(Rook, color: 'black')}
        let(:e6_w_bishop) {instance_double(Bishop, color: 'white')}
        let(:g3_w_rook) {instance_double(Rook, color: 'white')}
        let(:e2_b_bishop) {instance_double(Bishop, color: 'black')}
        let(:f5_b_pawn) {instance_double(Pawn, color: 'black')}

        it 'returns an array with coords for 3 sqs D, 4 sqs L, 4 sqs DL, 3 sqs UL, 3 sqs UR, 1 sq R, 1 sq DR' do
          allow(board_moves).to receive(:sq).with('a5').and_return(a5_b_rook)
          allow(board_moves).to receive(:sq).with('e6').and_return(e6_w_bishop)
          allow(board_moves).to receive(:sq).with('g3').and_return(g3_w_rook)
          allow(board_moves).to receive(:sq).with('e2').and_return(e2_b_bishop)
          allow(board_moves).to receive(:sq).with('f5').and_return(f5_b_pawn)

          expect(w_queen_middle.find_moves(board_moves)).to contain_exactly('a1', 'b2', 'c3', 'd4', 'd5', 'c5', 'b5', 'a5', 'f5', 'f4', 'e4', 'e3', 'e2', 'd6', 'c7', 'b8', 'f6', 'g7', 'h8')
        end
      end
    end
    context 'when queen is black' do
      context 'when queen is on corner' do
        subject(:b_queen_corner) {described_class.new('h1', 'black')}
        let(:h2_b_rook) {instance_double(Rook, color: 'black')}
        let(:e4_w_bishop) {instance_double(Bishop, color: 'white')}
        
        it 'returns an array with all sqs to it\'s left, 2 sqs UL, and 1 sq forward' do
          allow(board_moves).to receive(:sq).with('h2').and_return(h2_b_rook)
          allow(board_moves).to receive(:sq).with('e4').and_return(e4_w_bishop)

          expect(b_queen_corner.find_moves(board_moves)).to contain_exactly('a1', 'b1', 'c1', 'd1', 'e1', 'f1', 'g1', 'g2', 'f3', 'e4')
        end
      end
      context 'when queen is in middle of board' do
        subject(:b_queen_middle) {described_class.new('e5', 'black')}
        let(:a5_b_rook) {instance_double(Rook, color: 'black')}
        let(:e6_w_bishop) {instance_double(Bishop, color: 'white')}
        let(:g3_w_rook) {instance_double(Rook, color: 'white')}
        let(:e2_b_bishop) {instance_double(Bishop, color: 'black')}
        let(:f5_b_pawn) {instance_double(Pawn, color: 'black')}

        it 'returns an array with coords for 3 sqs D, 4 sqs L, 4 sqs DL, 3 sqs UL, 3 sqs UR, 1 sq R, 1 sq DR' do
          allow(board_moves).to receive(:sq).with('a5').and_return(a5_b_rook)
          allow(board_moves).to receive(:sq).with('e6').and_return(e6_w_bishop)
          allow(board_moves).to receive(:sq).with('g3').and_return(g3_w_rook)
          allow(board_moves).to receive(:sq).with('e2').and_return(e2_b_bishop)
          allow(board_moves).to receive(:sq).with('f5').and_return(f5_b_pawn)

          expect(b_queen_middle.find_moves(board_moves)).to contain_exactly('a1', 'b2', 'c3', 'd4', 'd5', 'c5', 'b5', 'f4', 'g3', 'e6', 'e4', 'e3', 'd6', 'c7', 'b8', 'f6', 'g7', 'h8')
        end
      end
    end
  end
end