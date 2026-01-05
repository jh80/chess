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
      context 'when an opponent piece is on diagonal, self color on other diagonal, and space in front is open' do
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
        let(:b_knight2) {instance_double(Knight, color: 'black', location: 'c4')}
        let(:b_knight) {instance_double(Knight, color: 'black', location: 'e4')}
        let(:b_pawn) {instance_double(Pawn, color: 'black', location: 'd4')}
        let(:board_bd_bf_bd) {instance_double(Board)}
        it 'returns array with coords of black piece and front space' do
          allow(board_bd_bf_bd).to receive(:sq).with('c4').and_return(b_knight2)
          allow(board_bd_bf_bd).to receive(:sq).with('d4').and_return(b_pawn)
          allow(board_bd_bf_bd).to receive(:sq).with('e4').and_return(b_knight)

          expect(w_pawn.find_moves(board_bd_bf_bd)).to contain_exactly('c4', 'e4')
        end
      end      
    end
    context 'when pawn is black' do
      subject(:b_pawn) {described_class.new('f5', 'black')}
      let(:board_black) {instance_double(Board)}
      let(:w_queen) {instance_double(Queen, color: 'white', location: 'e4')}
      let(:w_bishop) {instance_double(Bishop, color: 'white', location: 'f4')}
      let(:w_rook) {instance_double(Rook, color: 'white', location: 'g4')}
      let(:b_queen) {instance_double(Queen, color: 'black', location: 'e4')}
      let(:b_bishop) {instance_double(Bishop, color: 'black', location: 'f4')}
      let(:b_rook) {instance_double(Rook, color: 'black', location: 'g4')}      
      context 'when spot in front of pawn is open' do
        it 'returns an array with the front spot coords' do
          allow(board_black).to receive(:sq).with('e4').and_return(' ')
          allow(board_black).to receive(:sq).with('f4').and_return(' ')
          allow(board_black).to receive(:sq).with('g4').and_return(' ')

          expect(b_pawn.find_moves(board_black)).to contain_exactly('f4')
        end
      end
      context 'when opponent is in front of pawn and diagonal to the pawn' do
        it 'returns an array with opponent diagonal coords' do
          allow(board_black).to receive(:sq).with('e4').and_return(' ')
          allow(board_black).to receive(:sq).with('f4').and_return(w_bishop)
          allow(board_black).to receive(:sq).with('g4').and_return(w_rook)

          expect(b_pawn.find_moves(board_black)).to contain_exactly('g4')
        end        
      end
      context 'when self is in front of pawn' do
        it 'returns an empty array' do
          allow(board_black).to receive(:sq).with('e4').and_return(' ')
          allow(board_black).to receive(:sq).with('f4').and_return(b_bishop)
          allow(board_black).to receive(:sq).with('g4').and_return(' ')

          expect(b_pawn.find_moves(board_black)).to be_empty
        end     
      end
      context 'when an opponent piece is on diagonal and space in front is open' do
        it 'returns an array with coords of opponent diagonal and front sq' do
          allow(board_black).to receive(:sq).with('e4').and_return(w_queen)
          allow(board_black).to receive(:sq).with('f4').and_return(' ')
          allow(board_black).to receive(:sq).with('g4').and_return(' ')

          expect(b_pawn.find_moves(board_black)).to contain_exactly('e4', 'f4')
        end   
      end
      context 'when an opponent is on both diagonals and in front space' do
        it 'returns an array with both diagonals' do
          allow(board_black).to receive(:sq).with('e4').and_return(w_queen)
          allow(board_black).to receive(:sq).with('f4').and_return(w_bishop)
          allow(board_black).to receive(:sq).with('g4').and_return(w_rook)

          expect(b_pawn.find_moves(board_black)).to contain_exactly('e4', 'g4')
        end   
      end      
    end
    context 'when piece is on side edge' do
      let(:board_edge) {instance_double(Board)}
      context 'when with opponent on diagonal and open front' do
        context 'when piece is white' do
          subject(:w_pawn_edge) {described_class.new('h3', 'white')}
          let(:b_knight) {instance_double(Knight, color: 'black', location: 'g4')}

          it 'returns array with opponent diagonal and front' do
            allow(board_edge).to receive(:sq).with('g4').and_return(b_knight)
            allow(board_edge).to receive(:sq).with('h4').and_return(' ')

            expect(w_pawn_edge.find_moves(board_edge)).to contain_exactly('g4', 'h4')
          end
        end  
      end
      context 'when piece is black' do
        subject(:b_pawn_edge) {described_class.new('a6', 'black')}

        it 'returns array with coords of just front sq' do
          allow(board_edge).to receive(:sq).with('a5').and_return(' ')
          allow(board_edge).to receive(:sq).with('b5').and_return(' ')

          expect(b_pawn_edge.find_moves(board_edge)).to contain_exactly('a5')
        end
      end
    end
    context 'when piece is on top row of board' do
      it 'should not be expected to run find_move method with pawn in top row' do
        expect(true).to be false
      end
    end
    context 'when piece is in second row' do
      let(:board_2sq) {instance_double(Board)}
      context 'when piece is white' do
        subject(:w_pawn_2sq) {described_class.new('a2', 'white')}
        before do
          allow(board_2sq).to receive(:sq).with('a3').and_return(' ')
          allow(board_2sq).to receive(:sq).with('b3').and_return(' ')
        end
        it 'includes double move sq' do
          allow(board_2sq).to receive(:sq).with('a4').and_return(' ')

          expect(w_pawn_2sq.find_moves(board_2sq)).to contain_exactly('a3', 'a4')
        end

        context 'when opponents piece is in double move coords' do
          let(:b_bishop_2sq) {instance_double(Bishop, location: 'a4', color: 'white')}
          it 'does not include double move coords' do
            allow(board_2sq).to receive(:sq).with('a4').and_return(b_bishop_2sq)

            expect(w_pawn_2sq.find_moves(board_2sq)).to contain_exactly('a3')
          end
        end
      end
      context 'when piece is black' do
        subject(:b_pawn_2sq) {described_class.new('c7', 'black')}
        let(:w_knight_2sq) {instance_double(Knight, color: 'white', location: 'd6')}
        before do
          allow(board_2sq).to receive(:sq).with('c6').and_return(' ')
          allow(board_2sq).to receive(:sq).with('d6').and_return(w_knight_2sq)
          allow(board_2sq).to receive(:sq).with('b6').and_return(' ')          
        end
        it 'includes double move coords' do
          allow(board_2sq).to receive(:sq).with('c5').and_return(' ')

          expect(b_pawn_2sq.find_moves(board_2sq)).to contain_exactly('c6', 'c5', 'd6')
        end
        context 'when self piece is in double move sq' do
          let(:b_rook_2sq) {instance_double(Rook, color: 'black', location: 'c5')}
          it 'does not include double move coords' do
            allow(board_2sq).to receive(:sq).with('c5').and_return('')
          end
        end
      end
      context 'when piece has another piece in front of it' do
        subject(:b_pawn_2sq_blocked) {described_class.new('e7', 'black')}
        let(:w_rook_2sq_blocked) {instance_double(Rook, color: 'white', location:'e6')}
        before do
          allow(board_2sq).to receive(:sq).with('e6').and_return(w_rook_2sq_blocked)
          allow(board_2sq).to receive(:sq).with('d6').and_return(' ')
          allow(board_2sq).to receive(:sq).with('f6').and_return(' ')
          allow(board_2sq).to receive(:sq).with('e5').and_return(' ')
        end
        it 'does not include 2 sqs up from the piece' do
          expect(b_pawn_2sq_blocked.find_moves(board_2sq)).not_to include('e5')
        end
      end
    end
    context 'when a piece can en passant' do
      subject(:g3_b_pawn_enp) {described_class.new('g3', 'black')}
      let(:board_enp) {instance_double(Board)}
      before do
        g3_b_pawn_enp.instance_variable_set(:@enp, {move_to: 'f2', take: 'f3'})
        allow(board_enp).to receive(:sq).with('f2').and_return(' ')
        allow(board_enp).to receive(:sq).with('g2').and_return(' ')
        allow(board_enp).to receive(:sq).with('h2').and_return(' ')
      end
      it 'includes the en passant move' do
        expect(g3_b_pawn_enp.find_moves(board_enp)).to include('f2')
      end
    end
  end
  describe '#mark_enp_pawns' do
    context 'when dbl move is from black' do
      context 'when there is one enp pawn' do      
        subject(:f7_dbl_mv_pawn) {described_class.new('f7', 'black')}
        let(:board_1enpp) {instance_double(Board)}
        let(:g5_w_pawn) {described_class.new('g5', 'white')}
        before do
          allow(board_1enpp).to receive(:sq).with('g5').and_return(g5_w_pawn)
          allow(board_1enpp).to receive(:sq).with('e5').and_return(' ')
        end
        it 'returns an array with the enp pawn' do
          expect(f7_dbl_mv_pawn.mark_enp_pawns('f5', board_1enpp)).to eql([g5_w_pawn])
        end
        it 'changes @enp variable hash' do
          expect{f7_dbl_mv_pawn.mark_enp_pawns('f5', board_1enpp)}.to change{g5_w_pawn.enp}.from(nil).to({move_to: 'f6', take: 'f5'})
        end
      end
      context 'when dbl move is in an edge column with an enp pawn' do
        subject(:a7_dbl_mv_pawn) {described_class.new('a7', 'black')}
        let(:board_1enpp_edge) {instance_double(Board)}
        let(:b5_w_pawn) {described_class.new('b5', 'white')}
        before do
          allow(board_1enpp_edge).to receive(:sq).with('b5').and_return(b5_w_pawn)
          allow(board_1enpp_edge).to receive(:sq).with(false).and_return(false)
        end
        it 'returns an array with the enp pawn' do
          expect(a7_dbl_mv_pawn.mark_enp_pawns('a5', board_1enpp_edge)).to eql([b5_w_pawn])
        end
        it 'changes @enp variable hash' do
          expect{a7_dbl_mv_pawn.mark_enp_pawns('a5', board_1enpp_edge)}.to change{b5_w_pawn.enp}.from(nil).to({move_to: 'a6', take: 'a5'})
        end
      end
      context 'when there is an opponent bishop in enp spot' do
        subject(:g7_dbl_mv_pawn) {described_class.new('g7', 'black')}
        let(:board_enpp_bish) {instance_double(Board)}
        let(:f5_w_bishop) {instance_double(Bishop, color: 'white', location: 'f5', class: Bishop)}
        before do
          allow(board_enpp_bish).to receive(:sq).with('f5').and_return(f5_w_bishop)
          allow(board_enpp_bish).to receive(:sq).with('h5').and_return(' ')
        end
        it 'returns an empty array' do
          expect(g7_dbl_mv_pawn.mark_enp_pawns('g5', board_enpp_bish)).to eql([])
        end
      end
    end
    context 'when dbl move is from white' do
      subject(:b2_dbl_mv_pawn) {described_class.new('b2', 'white')}
      context 'when there are two enp pawns' do
        let(:a4_b_pawn) {described_class.new('a4', 'black')}
        let(:c4_b_pawn) {described_class.new('c4', 'black')}

        let(:board_2enpp) {instance_double(Board)}
        before do
          allow(board_2enpp).to receive(:sq).with('a4').and_return(a4_b_pawn)
          allow(board_2enpp).to receive(:sq).with('c4').and_return(c4_b_pawn)
        end
        it 'returns an array with the enp pawns' do
          expect(b2_dbl_mv_pawn.mark_enp_pawns('b4', board_2enpp)).to contain_exactly(a4_b_pawn, c4_b_pawn)
        end
        it 'changes @enp variable for left enp pawn' do
          expect{b2_dbl_mv_pawn.mark_enp_pawns('b4', board_2enpp)}.to change{a4_b_pawn.enp}.from(nil).to({move_to: 'b3', take: 'b4'})
        end
        it 'changes @enp variable for right enp pawn' do
          expect{b2_dbl_mv_pawn.mark_enp_pawns('b4', board_2enpp)}.to change{c4_b_pawn.enp}.from(nil).to({move_to: 'b3', take: 'b4'})
        end
      end       
      context 'when there are no enp pawns' do
        subject(:e2_dbl_mv_pawn) {described_class.new('e2', 'white')}
        let(:board_0enpp) {instance_double(Board)} 
        before do
          allow(board_0enpp).to receive(:sq).with('d4').and_return(' ')
          allow(board_0enpp).to receive(:sq).with('f4').and_return(' ')
        end
        it 'returns and empty array' do
          expect(e2_dbl_mv_pawn.mark_enp_pawns('e4', board_0enpp)).to eql([])
        end
      end
      context 'when there is one enp pawn and one self pawn in enp spot' do
        subject(:c2_dbl_mv_pawn) {described_class.new('c2', 'white')}
        let(:board_enpp_self_op) {instance_double(Board)}
        let(:b4_w_pawn) {described_class.new('b4', 'white')}
        let(:d4_b_pawn) {described_class.new('d4', 'black')}
        before do
          allow(board_enpp_self_op).to receive(:sq).with('b4').and_return(b4_w_pawn)
          allow(board_enpp_self_op).to receive(:sq).with('d4').and_return(d4_b_pawn)
        end
        it 'returns an array with just the opponent pawn' do
          expect(c2_dbl_mv_pawn.mark_enp_pawns('c4', board_enpp_self_op)).to eql([d4_b_pawn])
        end
        it 'changes the @enp variable for opponent pawn' do
          expect{c2_dbl_mv_pawn.mark_enp_pawns('c4', board_enpp_self_op)}.to change{d4_b_pawn.enp}.from(nil).to({move_to: 'c3', take: 'c4'})
        end
      end      
    end
  end
  describe '#find_move_type' do
    context 'when move type is standard' do
      subject(:f5_b_pawn) {described_class.new('f5', 'black')}
      let(:board_standard) {instance_double(Board)}
      let(:e4_w_pawn) {described_class.new('e4', 'white')}
      let(:g4_w_rook) {instance_double(Rook, location: 'g4', color: 'white')}
      before do
        allow(board_standard).to receive(:sq).with('e4').and_return(e4_w_pawn)
        allow(board_standard).to receive(:sq).with('f4').and_return(' ')
        allow(board_standard).to receive(:sq).with('g4').and_return(g4_w_rook)
      end
      context 'when move is one forward' do
        it 'returns :standard' do
          move_to = 'f4'
          expect(f5_b_pawn.find_move_type(move_to, board_standard)).to be :standard
        end
      end
      context 'when move is one diagonal' do
        it 'returns :standard' do
          move_to = 'g4'
          expect(f5_b_pawn.find_move_type(move_to, board_standard)).to be :standard          
        end
      end
    end
    context 'when move type is dbl' do
      subject(:a2_w_pawn) {described_class.new('a2', 'white')}
      let(:board_dbl) {instance_double(Board)}
      before do
        allow(board_dbl).to receive(:sq).with('a3').and_return(' ')
        allow(board_dbl).to receive(:sq).with('a4').and_return(' ')
        allow(board_dbl).to receive(:sq).with('b3').and_return(' ')
      end
      it 'returns :dbl' do
        move_to = 'a4'
        expect(a2_w_pawn.find_move_type(move_to, board_dbl)).to be :dbl
      end  
    end
    context 'when move type is enp' do
      subject(:d4_b_pawn) {described_class.new('d4', 'black')}
      let(:board_enp) {instance_double(Board)}
      before do
        allow(board_enp).to receive(:sq).with('c3').and_return(' ')
        allow(board_enp).to receive(:sq).with('d3').and_return(' ')
        allow(board_enp).to receive(:sq).with('e3').and_return(' ')
        d4_b_pawn.instance_variable_set(:@enp, {move_to: 'e3', take: 'e4'})
      end
      it 'returns :enp' do
        move_to = 'e3'
        expect(d4_b_pawn.find_move_type(move_to, board_enp)).to be :enp
      end
    end
    context 'when move is not in pawn capabilities' do
      subject(:g2_w_pawn) {described_class.new('g2', 'white')}
      let(:board_no_access) {instance_double(Board)}
      before do
        allow(board_no_access).to receive(:sq).with('f3').and_return(' ')
        allow(board_no_access).to receive(:sq).with('g3').and_return(' ')
        allow(board_no_access).to receive(:sq).with('h3').and_return(' ')
        allow(board_no_access).to receive(:sq).with('g4').and_return(' ')
      end
      it 'returns false' do
        no_access_move = 'e4'
        expect(g2_w_pawn.find_move_type(no_access_move, board_no_access)).to be false
      end
    end
    context 'when pawn is black' do
      context 'when move is promotion' do
        subject(:f2_b_pawn) {described_class.new('f2', 'black')}
        let(:board_promotion) {instance_double(Board)}
        before do
          allow(board_promotion).to receive(:sq).with('e1').and_return(' ')
          allow(board_promotion).to receive(:sq).with('f1').and_return(' ')
          allow(board_promotion).to receive(:sq).with('g1').and_return(' ')
        end
        it 'returns :promotion' do
          promotion_move = 'f1'
          expect(f2_b_pawn.find_move_type(promotion_move, board_promotion)).to eql(:promotion) 
        end  
        context 'when move is to promotion line but not available to pawn' do
          it 'returns false' do
            not_avail_promotion = 'e1'
            expect(f2_b_pawn.find_move_type(not_avail_promotion, board_promotion)).to be false
          end
        end    
      end
    end
    context 'when pawn is white' do
      context 'when move is promotion' do
        subject(:f7_w_pawn) {described_class.new('f7', 'white')}
        let(:board_promotion) {instance_double(Board)}
        before do
          allow(board_promotion).to receive(:sq).with('e8').and_return(' ')
          allow(board_promotion).to receive(:sq).with('f8').and_return(' ')
          allow(board_promotion).to receive(:sq).with('g8').and_return(' ')
        end
        it 'returns :promotion' do
          promotion_move = 'f8'
          expect(f7_w_pawn.find_move_type(promotion_move, board_promotion)).to eql(:promotion) 
        end
      end        
    end
  end
end