# frozen_string_literal: true

require_relative '../lib/rook'

describe Rook do
  describe '#find_moves' do
    let(:board_moves) {instance_double(Board)}
    
    #let(:c3_b_knight) {instance_double(Knight, color: 'black', location: 'c3')}
    #let(:b4_b_bishop) {instance_double(Bishop, color: 'black', location: 'b4')}
    #let(:d4_b_pawn) {instance_double(Pawn, color: 'black', location: 'd4')}
    context 'when rook is white' do
      subject(:w_rook) {described_class.new('c4', 'white')}

      let(:d4_w_pawn) {instance_double(Pawn, color: 'white', location: 'd4')}
      let(:b4_w_bishop) {instance_double(Bishop, color: 'white', location: 'b4')}
      let(:c7_b_queen) {instance_double(Queen, color: 'black', location: 'c7')}
      let(:c3_w_knight) {instance_double(Knight, color: 'white', location: 'c3')}
      context 'when white is to the side and back, black is three spaces forward' do
        it 'returns an array with coords of the forward 3 sqs' do
          allow(board_moves).to receive(:sq).and_return(' ')
          allow(board_moves).to receive(:sq).with('b4').and_return(b4_w_bishop)
          allow(board_moves).to receive(:sq).with('c3').and_return(c3_w_knight)
          allow(board_moves).to receive(:sq).with('d4').and_return(d4_w_pawn)
          allow(board_moves).to receive(:sq).with('c7').and_return(c7_b_queen)
          
          expect(w_rook.find_moves(board_moves)).to contain_exactly('c5', 'c6', 'c7')
        end
      end
      context 'when white is on both sides and 2 back, black is 1 forward' do
        let(:c2_w_knight) {instance_double(Knight, color: 'white')}
        let(:c5_b_queen) {instance_double(Queen, color: 'black')}
        it 'returns an array with coords of the 1 sq forward and 1 sq back' do
          allow(board_moves).to receive(:sq).and_return(' ')
          allow(board_moves).to receive(:sq).with('b4').and_return(b4_w_bishop)
          allow(board_moves).to receive(:sq).with('c2').and_return(c2_w_knight)
          allow(board_moves).to receive(:sq).with('d4').and_return(d4_w_pawn)
          allow(board_moves).to receive(:sq).with('c5').and_return(c5_b_queen)
          
          expect(w_rook.find_moves(board_moves)).to contain_exactly('c5', 'c3')
        end
      end
    end
    context 'when rook is black' do
      
    end
  end
end