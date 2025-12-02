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
      context 'when king is completely surrounded by black' do
        subject(:c5_b_king) {described_class.new('c5', 'black')}
        let(:d4_b_rook) {instance_double(Rook, location: 'd4', color: 'black')}
        let(:d5_b_knight) {instance_double(Knight, location: 'd5', color: 'black')}
        let(:b4_b_rook) {instance_double(Rook, color: 'black')}
        let(:d6_b_bishop) {instance_double(Bishop, color: 'black')}
        let(:c6_b_queen) {instance_double(Queen, color: 'black')}
        let(:b5_b_bishop) {instance_double(Bishop, color: 'black')}
        let(:c4_b_pawn) {instance_double(Pawn, color: 'black')}
        let(:b6_b_pawn) {instance_double(Pawn, color: 'black')}
        it 'returns an empty array' do
          allow(board_moves).to receive(:sq).with('d4').and_return(d4_b_rook)
          allow(board_moves).to receive(:sq).with('d5').and_return(d5_b_knight)
          allow(board_moves).to receive(:sq).with('b4').and_return(b4_b_rook)
          allow(board_moves).to receive(:sq).with('d6').and_return(d6_b_bishop)
          allow(board_moves).to receive(:sq).with('c6').and_return(c6_b_queen)
          allow(board_moves).to receive(:sq).with('b5').and_return(b5_b_bishop)
          allow(board_moves).to receive(:sq).with('c4').and_return(c4_b_pawn)
          allow(board_moves).to receive(:sq).with('b6').and_return(b6_b_pawn)

          expect(c5_b_king.find_moves(board_moves)).to be_empty
        end
      end
      context 'when UL open, U black, UR black, R open, DR open, D white, DL white, L white' do
        subject(:g4_b_king) {described_class.new('g4', 'black')}
        let(:g3_b_rook) {instance_double(Rook, color: 'black')}
        let(:f3_b_pawn) {instance_double(Pawn, color: 'black')}     
        let(:g5_w_bishop) {instance_double(Bishop, color: 'white')}
        let(:h5_w_rook) {instance_double(Rook, color: 'white')}
        let(:h4_w_queen) {instance_double(Queen, color: 'white')}
        it 'returns an array with coords to UL, R, DR, D, DL, L' do
          allow(board_moves).to receive(:sq).with('g3').and_return(g3_b_rook)
          allow(board_moves).to receive(:sq).with('f3').and_return(f3_b_pawn)
          allow(board_moves).to receive(:sq).with('g5').and_return(g5_w_bishop)
          allow(board_moves).to receive(:sq).with('h5').and_return(h5_w_rook)
          allow(board_moves).to receive(:sq).with('h4').and_return(h4_w_queen)

          expect(g4_b_king.find_moves(board_moves)).to contain_exactly('h5', 'h4', 'h3', 'g5', 'f5', 'f4')
        end
      end
    end
    context 'when king is white' do
      context 'when UL open, U black, UR black, R open, DR open, D white, DL white, L white' do
        subject(:g4_w_king) {described_class.new('g4', 'white')}
        let(:g3_b_rook) {instance_double(Rook, color: 'black')}
        let(:f3_b_pawn) {instance_double(Pawn, color: 'black')}     
        let(:g5_w_bishop) {instance_double(Bishop, color: 'white')}
        let(:h5_w_rook) {instance_double(Rook, color: 'white')}
        let(:h4_w_queen) {instance_double(Queen, color: 'white')}
        it 'returns an array with coords to UL, R, DR, D, DL, L' do
          allow(board_moves).to receive(:sq).with('g3').and_return(g3_b_rook)
          allow(board_moves).to receive(:sq).with('f3').and_return(f3_b_pawn)
          allow(board_moves).to receive(:sq).with('g5').and_return(g5_w_bishop)
          allow(board_moves).to receive(:sq).with('h5').and_return(h5_w_rook)
          allow(board_moves).to receive(:sq).with('h4').and_return(h4_w_queen)

          expect(g4_w_king.find_moves(board_moves)).to contain_exactly('f3', 'f4', 'f5', 'g3', 'h3')
        end      
      end
    end
  end
end