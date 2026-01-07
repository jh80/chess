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
      context 'when king can castle' do
        subject(:e8_b_king) {described_class.new('e8', 'black')}
        let(:a8_b_rook) {instance_double(Rook, color: 'black', location: 'a8', has_moved: false)}
        let(:board_with_mid_move) {instance_double(FilteredBoard)}
        before do
          allow(board_moves).to receive(:sq).with('e8').and_return(e8_b_king)
          allow(board_moves).to receive(:sq).with('a8').and_return(a8_b_rook)
          allow(board_moves).to receive(:in_check?).with('black').and_return(false)
          allow(FilteredBoard).to receive(:new).and_return(board_with_mid_move)
          allow(board_moves).to receive(:in_check?).with('black', board_with_mid_move).and_return(false)
        end
        it 'returns an array with coords to L, UL, U, UR, R, and long castle' do
          expect(e8_b_king.find_moves(board_moves)).to contain_exactly('f8', 'f7', 'e7', 'd7', 'd8', 'c8')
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
      context 'when king can castle both ways' do
        subject(:e1_w_king) {described_class.new('e1', 'white')}
        let(:h1_w_rook) {instance_double(Rook, color: 'white', location: 'h1', has_moved: false)}
        let(:a1_w_rook) {instance_double(Rook, color: 'whtie', location: 'a1', has_moved: false)}
        let(:board_with_mid_move) {instance_double(FilteredBoard)}
        before do
          allow(board_moves).to receive(:sq).with('e1').and_return(e1_w_king)
          allow(board_moves).to receive(:sq).with('h1').and_return(h1_w_rook)
          allow(board_moves).to receive(:sq).with('a1').and_return(a1_w_rook)
          allow(board_moves).to receive(:in_check?).with('white').and_return(false)
          allow(FilteredBoard).to receive(:new).and_return(board_with_mid_move)
          allow(board_moves).to receive(:in_check?).with('white', board_with_mid_move).and_return(false)
        end
        it 'returns an array with coords to L, UL, U, UR, R, and short & long castle' do
          expect(e1_w_king.find_moves(board_moves)).to contain_exactly('f1', 'f2', 'e2', 'd2', 'd1', 'g1', 'c1')
        end        
      end
    end
  end
  describe '#find_move_type' do
    context 'when move is a castling move' do
      context 'when king is black' do
        context 'when long castling' do
          subject(:b_king_castler) {described_class.new('e8', 'black')}

          let(:b_rook_castler) {instance_double(Rook, location: 'a8', color: 'black', has_moved: false)}
          let(:board_castle_b) {instance_double(Board, king: {'black' => b_king_castler}, in_play: {'white' => []})}
          let(:board_with_mid_move) {instance_double(FilteredBoard)}
          before do
            allow(board_castle_b).to receive(:sq).and_return(' ')
            allow(board_castle_b).to receive(:sq).with('e8').and_return(b_king_castler)
            allow(board_castle_b).to receive(:sq).with('a8').and_return(b_rook_castler)
            allow(board_castle_b).to receive(:in_check?).with('black').and_return(false)
            allow(FilteredBoard).to receive(:new).and_return(board_with_mid_move)
            allow(board_castle_b).to receive(:in_check?).with('black', board_with_mid_move).and_return(false)
          end
          it 'returns :castle' do
            move_to = 'c8'
            expect(b_king_castler.find_move_type(move_to, board_castle_b)).to eql(:castle)
          end          
        end
      end
      context 'when king is white' do
        context 'when short castling' do
          subject(:w_king_castler) {described_class.new('e1', 'white')}

          let(:w_rook_castler) {instance_double(Rook, location: 'h1', color: 'white', has_moved: 'false')}
          let(:board_castle_w) {instance_double(Board)}
          before do
            allow(board_castle_w).to receive(:sq).and_return(' ')
            allow(board_castle_w).to receive(:sq).with('e1').and_return(w_king_castler)
            allow(board_castle_w).to receive(:sq).with('h1').and_return(w_rook_castler)
            allow(board_castle_w).to receive(:in_check?).with('white').and_return(false)
          end
          it 'returns :castle' do
            move_to = 'g1'
            expect(w_king_castler.find_move_type(move_to, board_castle_w))
          end          
        end
      end
    end
    context 'when move could be castle if not for:' do
      context 'when king is black' do
        subject(:b_king) {described_class.new('e8', 'black')}
        let(:board_would_be_castle) {instance_double(Board)}
        context 'path is not clear' do
          let(:a8_b_rook) {instance_double(Rook, location: 'a8', color: 'black', has_moved: false)}
          let(:b8_b_knight) {instance_double(Knight, location: 'b8', color: 'black')}
          before do
            allow(board_would_be_castle).to receive(:sq).and_return(' ')
            allow(board_would_be_castle).to receive(:sq).with('e8').and_return(b_king)
            allow(board_would_be_castle).to receive(:sq).with('a8').and_return(a8_b_rook)
            allow(board_would_be_castle).to receive(:sq).with('b8').and_return(b8_b_knight)
            allow(board_would_be_castle).to receive(:in_check?).with('black').and_return(false)
          end
          it 'returns false' do
            move_to = 'c8'
            expect(b_king.find_move_type(move_to, board_would_be_castle)).to be false
          end
        end
        context 'king is in check' do
          let(:h8_b_rook) {instance_double(Rook, location: 'h8', color: 'black', has_moved: false)}
          let(:e5_w_rook) {instance_double(Rook, location: 'e5', color: 'white')}
          before do
            allow(board_would_be_castle).to receive(:sq).and_return(' ')
            allow(board_would_be_castle).to receive(:sq).with('e8').and_return(b_king)
            allow(board_would_be_castle).to receive(:sq).with('h8').and_return(h8_b_rook)
            allow(board_would_be_castle).to receive(:sq).with('e5').and_return(e5_w_rook)
            allow(board_would_be_castle).to receive(:in_check?).with('black').and_return(true)
          end
          it 'returns false' do
            move_to = 'g8'
            expect(b_king.find_move_type(move_to, board_would_be_castle)).to be false
          end        
        end
        context 'king has moved' do
          let(:h8_b_rook) {instance_double(Rook, location: 'h8', color: 'black')}
          before do
            b_king.instance_variable_set(:@has_moved, true)
            allow(board_would_be_castle).to receive(:sq).and_return(' ')
            allow(board_would_be_castle).to receive(:sq).with('e8').and_return(b_king)
            allow(board_would_be_castle).to receive(:sq).with('h8').and_return(h8_b_rook)
            allow(board_would_be_castle).to receive(:in_check?).with('black').and_return(false)            
          end
          it 'returns false' do
            move_to = 'g8'
            expect(b_king.find_move_type(move_to, board_would_be_castle)).to be false
          end        
        end        
      end
      context 'when king is white' do 
        subject(:w_king) {described_class.new('e1', 'white')}
        let(:board_wbc_w_king) {instance_double(Board, king: {'white' => w_king})}
        context 'rook has moved' do
          let(:a1_w_rook) {instance_double(Rook, location: 'a1', color: 'white', has_moved: true)}
          before do
            allow(board_wbc_w_king).to receive(:sq).and_return(' ')
            allow(board_wbc_w_king).to receive(:sq).with('a1').and_return(a1_w_rook)
            allow(board_wbc_w_king).to receive(:in_check?).with('white').and_return(false)
          end
          it 'returns false' do
            move_to = 'c1'
            expect(w_king.find_move_type(move_to, board_wbc_w_king)).to be false
          end        
        end
        context 'rook not in place' do
          before do
            allow(board_wbc_w_king).to receive(:sq).and_return(' ')
            allow(board_wbc_w_king).to receive(:in_check?).with('white').and_return(false)
          end
          it 'returns false' do
            move_to = 'c1'
            expect(w_king.find_move_type(move_to, board_wbc_w_king)).to be false
          end
        end
        context 'a piece other than rook is in rooks place' do
          let(:a1_b_pawn) {instance_double(Pawn, location: 'a1', color: 'black')}
          before do
            allow(board_wbc_w_king).to receive(:sq).and_return(' ')
            allow(board_wbc_w_king).to receive(:sq).with('h1').and_return(a1_b_pawn)
          end
          it 'returns false' do
            move_to = 'c1'
            expect(w_king.find_move_type(move_to, board_wbc_w_king)).to be false
          end
        end
        context 'king is moving over check' do
          let(:h1_w_rook) {instance_double(Rook, location: 'h1', color: 'white', has_moved: false)}
          let(:fb_1_step_right) {instance_double(FilteredBoard)}
          before do
            allow(board_wbc_w_king).to receive(:sq).and_return(' ')
            allow(board_wbc_w_king).to receive(:sq).with('h1').and_return(h1_w_rook)
            allow(board_wbc_w_king).to receive(:sq).with('e1').and_return(w_king)
            allow(board_wbc_w_king).to receive(:in_check?).with('white').and_return(false)
            allow(board_wbc_w_king).to receive(:in_check?).with('white', fb_1_step_right).and_return(true)
            allow(FilteredBoard).to receive(:new).and_return(fb_1_step_right)
          end
          context 'when check is in one step' do
            it 'returns false' do
              move_to = 'g1'
              expect(w_king.find_move_type(move_to, board_wbc_w_king)).to be false
            end                
          end
        end 
      end
    end
    context 'when move is a standard move' do
      subject(:b_king_standard) {described_class.new('e8', 'black')}

      let(:board_standard) {instance_double(Board, in_play: {'black' => [b_king_standard], 'white' => []})}
      before do
        allow(board_standard).to receive(:sq).and_return(' ')
        allow(board_standard).to receive(:sq).with('e8').and_return(b_king_standard)
      end
      it 'returns :standard' do
        move_to = 'e7'
        expect(b_king_standard.find_move_type(move_to, board_standard)).to eql(:standard)
      end
    end
    context 'when move is not a move king can make' do
      subject(:b_king_not_a_move) {described_class.new('e8', 'black')}

      let(:board_not_a_move) {instance_double(Board)}
      before do
        allow(board_not_a_move).to receive(:sq).and_return(' ')
        allow(board_not_a_move).to receive(:sq).with('e8').and_return(b_king_not_a_move)
      end
      it 'returns false' do
        move_to = 'e3'
        expect(b_king_not_a_move.find_move_type(move_to, board_not_a_move)).to be false
      end
    end
  end
end