# frozen_string_literal: true

require_relative '../lib/pawn'

describe Pawn do
  describe '#find_moves' do
    context 'when pawn is white' do
      subject(:w_pawn) {described_class.new('d3', 'white')}
      
      context 'when spot in front of pawn is open, no pieces on diagonals' do
        # let(:board) {instance_double(Board, squares: { 
        #   'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'd' => {'1' => ' ', '2' => ' ', '3' => w_pawn, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        # })}
        let(:board_forward) {instance_double(Board)}
        it 'returns array with just the space in front' do
          allow(board_forward).to receive(:sq).with('c4'). and_return(' ')
          allow(board_forward).to receive(:sq).with('d4'). and_return(' ')
          allow(board_forward).to receive(:sq).with('e4'). and_return(' ')
          expect(w_pawn.find_moves(board_forward)).to contain_exactly('d4')
        end
      end
      
      context 'when opponent is in front of pawn and diagonal to the pawn' do
        let(:b_knight) {instance_double(Knight, color: 'black', location: 'c4')}
        let(:b_pawn) {instance_double(Pawn, color: 'black', location: 'd4')}
        # let(:board) {instance_double(Board, squares: { 
        #   'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => b_knight, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'd' => {'1' => ' ', '2' => ' ', '3' => w_pawn, '4' => b_pawn, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        #   'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        # })}
        let(:board_bd_bf) {instance_double(Board)}
        it 'returns array with coords to sq diagonal with piece' do
          allow(board_bd_bf).to receive(:sq).with('c4'). and_return(b_knight)
          allow(board_bd_bf).to receive(:sq).with('d4'). and_return(b_pawn)
          allow(board_bd_bf).to receive(:sq).with('e4'). and_return(' ')
          expect(w_pawn.find_moves(board_bd_bf)).to contain_exactly('c4')
        end
      end
      context 'when self color is in front of pawn' do
        let(:w_pawn2) {instance_double(Pawn, color: 'white', location: 'd4')}
        let(:board_wf) {instance_double(Board)}
        it 'returns empty array' do
          allow(board_wf).to receive(:sq).with('c4'). and_return(' ')
          allow(board_wf).to receive(:sq).with('d4'). and_return(w_pawn2)
          allow(board_wf).to receive(:sq).with('e4'). and_return(' ')
          expect(w_pawn.find_moves(board_wf)).to be_empty
        end        
      end
      context 'when an opponent piece is on diagonal away, self color on other diagonal, and space in front is open' do
        let(:w_knight) {instance_double(Knight, color: 'white', location: 'c4')}
        let(:b_knight) {instance_double(Knight, color: 'black', location: 'e4')}
        let(:board_wd_bd) {instance_double(Board)}
        it 'returns array with coords of black piece and front space' do
          allow(board_wd_bd).to receive(:sq).with('c4').and_return(w_knight)
          allow(board_wd_bd).to receive(:sq).with('d4').and_return(' ')
          allow(board_wd_bd).to receive(:sq).with('e4').and_return(b_knight)
          expect(w_pawn.find_moves(board_wd_bd)).to contain_exactly('e4', 'd4')
        end
      end
      context 'when an opponent is on both diagonals and in front space' do
        
      end      
    end
    context 'when pawn is black' do
      context 'when spot in front of pawn is open' do
        
      end
      context 'when opponent is in front of pawn and diagonal to the pawn' do
        
      end
      context 'when self is in front of pawn' do
        
      end
      context 'when an opponent piece is on diagonal away and space in front is open' do
        
      end
      context 'when an opponent is on both diagonals and in front space' do
        
      end      
    end
    context 'piece on edge' 
    context 'piece other side of board'
  end
end