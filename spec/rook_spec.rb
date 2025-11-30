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
      context 'when white is to the side and back, black is three spaces forward' do
        let(:c7_b_queen) {instance_double(Queen, color: 'black', location: 'c7')}
        let(:c3_w_knight) {instance_double(Knight, color: 'white', location: 'c3')}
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
      context 'when there is no other piece before the end of the board' do
        context 'when white is 2 to the left, and 4 ahead, no one on right, and black is 2 back' do
          let(:a4_w_bishop) {instance_double(Bishop, color: 'white')}
          let(:c2_b_knight) {instance_double(Knight, color: 'black')}
          let(:c8_w_queen) {instance_double(Knight, color: 'white')}
          it 'returns an array with coords of the 3 sqs ahead, 5 sqs to the right, 2 sqs back, 1 sq to the left' do
            allow(board_moves).to receive(:sq).and_return(' ')
            allow(board_moves).to receive(:sq).with('a4').and_return(a4_w_bishop)
            allow(board_moves).to receive(:sq).with('c2').and_return(c2_b_knight)
            allow(board_moves).to receive(:sq).with('c8').and_return(c8_w_queen)

            expect(w_rook.find_moves(board_moves)).to contain_exactly('c5', 'c6', 'c7', 'd4', 'e4', 'f4', 'g4', 'h4', 'c3', 'c2', 'b4')  
          end
        end        
      end

    end
    context 'when rook is black' do
      
    end
  end
end