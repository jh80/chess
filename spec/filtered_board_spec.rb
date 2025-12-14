# frozen_string_literal: true

require_relative '../lib/filtered_board'

describe FilteredBoard do
  describe '#sq' do
    let(:e2_w_pawn) {instance_double(Pawn, color: 'white', location: 'e2', find_moves: ['e3'])}
    let(:a5_b_pawn) {instance_double(Pawn, color: 'black', location: 'a5', find_moves: ['a4'])}

    # king is an empty hash since the kings aren't used, king is just called when initializing a FilteredBoard
    let(:board) {instance_double(Board, in_play_black: [a5_b_pawn], in_play_white: [e2_w_pawn], king: {})}
    subject(:filtered_board) {described_class.new(board, 'a5', 'a6')}
    before do
      allow(board).to receive(:sq).with('a5').and_return(a5_b_pawn)
      allow(board).to receive(:sq).with('a6').and_return(' ')
      allow(board).to receive(:sq).with('e2').and_return(e2_w_pawn)
    end
    context 'when looking at from override sq' do
      it 'returns the override value of from override sq' do
        expect(filtered_board.sq('a5')).to eql(' ')
      end      
    end
    context 'when looking at to override sq' do
      it 'returns the override value of to override sq' do
        expect(filtered_board.sq('a6')).to eql(a5_b_pawn)
      end      
    end
    context 'when looking at not an override sq' do
      it 'returns the true value of not override sq' do
        expect(filtered_board.sq('e2')).to eql(e2_w_pawn)
      end
    end
  end

  describe '#filter_opponents_in_play' do
    
    let(:g6_b_queen) {instance_double(Queen, color: 'black', location: 'g6', find_moves: ['g1', 'g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'h6', 'f6', 'h5', 'h7', 'f7', 'e8'])}
    let(:e6_b_king) {instance_double(King, color: 'black', location: 'e6', find_moves: ['e5', 'd5', 'd6', 'd7', 'e7', 'f7', 'f6'])}
    let(:f5_b_rook) {instance_double(Rook, color: 'black', location: 'f5', find_moves: ['f3', 'f4', 'f6', 'f7', 'f8', 'a5', 'b5', 'c5', 'd5', 'e5', 'g5', 'h5'])}
    let(:c6_b_bishop) {instance_double(Bishop, color: 'black', location: 'c6', find_moves: ['a4', 'b5', 'd7', 'e8', 'd5', 'b7', 'a8'])}      

    let(:e4_w_pawn) {instance_double(Pawn, color: 'white', location: 'e4', find_moves: ['e5', 'f5'])}
    let(:f3_w_king) {instance_double(King, color: 'white', location: 'f3', find_moves: ['f4', 'g4', 'g3', 'g2', 'f2', 'e2'])}
    let(:a5_w_rook) {instance_double(Rook, color: 'white', location: 'a5', find_moves: ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a5', 'b5', 'c5', 'd5', 'e5', 'f5'])}    
    
    let(:board_opsip) {instance_double(Board, 
      in_play_black: [g6_b_queen, e6_b_king, f5_b_rook, c6_b_bishop],
      in_play_white: [e4_w_pawn, f3_w_king, a5_w_rook],
      king: {'black' => e6_b_king, 'white' => f3_w_king}
      )}
    context 'when moved piece is black' do
      subject(:a5f5_filtered_board) {described_class.new(board_opsip, 'a5', 'f5')}
      it 'contains all the opponent pieces in play except for taken piece' do
        allow(board_opsip).to receive(:sq).with('a5').and_return(a5_w_rook)
        allow(board_opsip).to receive(:sq).with('f5').and_return(f5_b_rook)
        move_from_coords = 'a5'
        move_to_coords = 'f5'
        expect(a5f5_filtered_board.filter_opponents_in_play(move_from_coords, move_to_coords)).to contain_exactly(g6_b_queen, e6_b_king, c6_b_bishop)
      end      
    end
    context 'when moved piece is white' do
      subject(:c6e4_filtered_board) {described_class.new(board_opsip, 'c6', 'e4')}
      it 'contains all the opponent pieces in play except for taken piece' do
        allow(board_opsip).to receive(:sq).with('c6').and_return(c6_b_bishop)
        allow(board_opsip).to receive(:sq).with('e4').and_return(e4_w_pawn)
        move_from_coords = 'c6'
        move_to_coords = 'e4'
        expect(c6e4_filtered_board.filter_opponents_in_play(move_from_coords, move_to_coords)).to contain_exactly(f3_w_king, a5_w_rook)
      end
    end
  end
  describe '#in_play_black' do
    let(:g6_b_queen) {instance_double(Queen, color: 'black', location: 'g6', find_moves: ['g1', 'g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'h6', 'f6', 'h5', 'h7', 'f7', 'e8'])}
    let(:e6_b_king) {instance_double(King, color: 'black', location: 'e6', find_moves: ['e5', 'd5', 'd6', 'd7', 'e7', 'f7', 'f6'])}
    let(:f5_b_rook) {instance_double(Rook, color: 'black', location: 'f5', find_moves: ['f3', 'f4', 'f6', 'f7', 'f8', 'a5', 'b5', 'c5', 'd5', 'e5', 'g5', 'h5'])}
    let(:c6_b_bishop) {instance_double(Bishop, color: 'black', location: 'c6', find_moves: ['a4', 'b5', 'd7', 'e8', 'd5', 'b7', 'a8'])}      

    let(:e4_w_pawn) {instance_double(Pawn, color: 'white', location: 'e4', find_moves: ['e5', 'f5'])}
    let(:f3_w_king) {instance_double(King, color: 'white', location: 'f3', find_moves: ['f4', 'g4', 'g3', 'g2', 'f2', 'e2'])}
    let(:a5_w_rook) {instance_double(Rook, color: 'white', location: 'a5', find_moves: ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a5', 'b5', 'c5', 'd5', 'e5', 'f5'])}    
    
    let(:board_ipb) {instance_double(Board,
      in_play_black: [g6_b_queen, e6_b_king, f5_b_rook, c6_b_bishop],
      in_play_white: [e4_w_pawn, f3_w_king, a5_w_rook],
      king: {'black' => e6_b_king, 'white' => f3_w_king}
      )}
    
    context 'when white takes black' do
      subject(:a5f5_filtered_board) {described_class.new(board_ipb, 'a5', 'f5')}
      before do
        allow(board_ipb).to receive(:sq).with('a5').and_return(a5_w_rook)
        allow(board_ipb).to receive(:sq).with('f5').and_return(f5_b_rook)        
      end
      it 'contains all the black pieces in play except for any taken piece' do
        expect(a5f5_filtered_board.in_play_black).to contain_exactly(g6_b_queen, e6_b_king, c6_b_bishop)
      end
      # This test may not test anything real, considering board_ipd and it's response to in_play_black is mocked/stubbed
      it 'does not change in_play_black of original board' do
        expect {a5f5_filtered_board.in_play_black}.not_to change {board_ipb.in_play_black}
      end
    end
    context 'when black takes white' do
      subject(:c6e4_filtered_board) {described_class.new(board_ipb, 'c6', 'e4')}
      before do
        allow(board_ipb).to receive(:sq).with('c6').and_return(c6_b_bishop)
        allow(board_ipb).to receive(:sq).with('e4').and_return(e4_w_pawn)
      end
      it 'contains all the black pieces' do
        expect(c6e4_filtered_board.in_play_black).to contain_exactly(g6_b_queen, e6_b_king, f5_b_rook, c6_b_bishop)
      end
      # This test may not test anything real, considering board_ipd and it's response to in_play_black is mocked/stubbed
      # Try testing for a call to change board_ipb.in_play_black
      it 'does not change in_play_black of original board' do
        expect {c6e4_filtered_board.in_play_black}.not_to change {board_ipb.in_play_black}
      end
    end
  end
  describe '#in_play_white' do
    let(:g6_b_queen) {instance_double(Queen, color: 'black', location: 'g6', find_moves: ['g1', 'g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'h6', 'f6', 'h5', 'h7', 'f7', 'e8'])}
    let(:e6_b_king) {instance_double(King, color: 'black', location: 'e6', find_moves: ['e5', 'd5', 'd6', 'd7', 'e7', 'f7', 'f6'])}
    let(:f5_b_rook) {instance_double(Rook, color: 'black', location: 'f5', find_moves: ['f3', 'f4', 'f6', 'f7', 'f8', 'a5', 'b5', 'c5', 'd5', 'e5', 'g5', 'h5'])}
    let(:c6_b_bishop) {instance_double(Bishop, color: 'black', location: 'c6', find_moves: ['a4', 'b5', 'd7', 'e8', 'd5', 'b7', 'a8'])}      

    let(:e4_w_pawn) {instance_double(Pawn, color: 'white', location: 'e4', find_moves: ['e5', 'f5'])}
    let(:f3_w_king) {instance_double(King, color: 'white', location: 'f3', find_moves: ['f4', 'g4', 'g3', 'g2', 'f2', 'e2'])}
    let(:a5_w_rook) {instance_double(Rook, color: 'white', location: 'a5', find_moves: ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a5', 'b5', 'c5', 'd5', 'e5', 'f5'])}    
    
    let(:board_ipb) {instance_double(Board,
    in_play_black: [g6_b_queen, e6_b_king, f5_b_rook, c6_b_bishop],
    in_play_white: [e4_w_pawn, f3_w_king, a5_w_rook],
    king: {'black' => e6_b_king, 'white' => f3_w_king}
    )}
    
    context 'when white takes black' do
      subject(:a5f5_filtered_board) {described_class.new(board_ipb, 'a5', 'f5')}
      before do
        allow(board_ipb).to receive(:sq).with('a5').and_return(a5_w_rook)
        allow(board_ipb).to receive(:sq).with('f5').and_return(f5_b_rook)        
      end
      it 'contains all the white pieces in play' do
        expect(a5f5_filtered_board.in_play_white).to contain_exactly(e4_w_pawn, f3_w_king, a5_w_rook)
      end
      # This test may not test anything real, considering board_ipd and it's response to in_play_black is mocked/stubbed
      it 'does not change in_play_white of original board' do
        expect {a5f5_filtered_board.in_play_white}.not_to change {board_ipb.in_play_white}
      end
    end
    context 'when black takes white' do
      subject(:c6e4_filtered_board) {described_class.new(board_ipb, 'c6', 'e4')}
      before do
        allow(board_ipb).to receive(:sq).with('c6').and_return(c6_b_bishop)
        allow(board_ipb).to receive(:sq).with('e4').and_return(e4_w_pawn)
      end
      it 'contains all the white pieces excepte for taken piece' do
        expect(c6e4_filtered_board.in_play_white).to contain_exactly(f3_w_king, a5_w_rook)
      end
      # This test may not test anything real, considering board_ipd and it's response to in_play_black is mocked/stubbed
      # Try testing for a call to change board_ipb.in_play_black
      it 'does not change in_play_white of original board' do
        expect {c6e4_filtered_board.in_play_white}.not_to change {board_ipb.in_play_white}
      end
    end
  end
  describe '#king' do
    let(:f6_b_king) {instance_double(King, color: 'black', location: 'f6', class: King)}
    let(:h3_w_king) {instance_double(King, color: 'white', location: 'h3', class: King)}
    let(:board_king) {instance_double(Board, king: {'black' => f6_b_king, 'white' => h3_w_king}, in_play_black: [f6_b_king], in_play_white: [h3_w_king])}
    context 'when king is moved' do
      before do
        allow(board_king).to receive(:sq).with('f6').and_return(f6_b_king)
        allow(board_king).to receive(:sq).with('h3').and_return(h3_w_king)
      end
      context 'when black king is moved' do
        subject(:kingb_filtered_board) {described_class.new(board_king, 'f6', 'g5')}
        it 'returns a hash where key "black" holds a king object with correct moved to location' do
          expect(kingb_filtered_board.king['black'].location).to be('g5')
        end
        it 'returns a hash where key "black" holds a king object with color "black"' do
          expect(kingb_filtered_board.king['black'].color).to be('black')
        end
        it 'returns a hash where key "white" holds an object with the correct location of the unmoved king' do
          expect(kingb_filtered_board.king['white'].location).to be('h3')
        end
        it 'returns a hash where key "white" holds an object with the color "white"' do
          expect(kingb_filtered_board.king['white'].color).to be('white')
        end  
      end
      context 'when white king is moved' do
        subject(:kingw_filtered_board) {described_class.new(board_king, 'h3', 'h4')}
        it 'returns a hash where key "white" holds a king object with correct moved to location' do
          expect(kingw_filtered_board.king['white'].location).to be('h4')
        end
        it 'returns a hash where key "white" holds a king object with color "white"' do
          expect(kingw_filtered_board.king['white'].color).to be('white')
        end
        it 'returns a hash where key "black" holds an object with the correct location of the unmoved king' do
          expect(kingw_filtered_board.king['black'].location).to be('f6')
        end
        it 'returns a hash where key "black" holds an object with the color "black"' do
          expect(kingw_filtered_board.king['black'].color).to be('black')
        end        
      end      
    end
    context 'when a pawn is moved' do
      let(:e5_b_pawn) {instance_double(Pawn, color: 'black', location: 'e5')}
      subject(:pawn_filtered_board) {described_class.new(board_king, 'e5', 'e4')}
      it 'returns a hash with the real location of both kings' do
        allow(board_king).to receive(:sq).with('e5').and_return(e5_b_pawn)
        expect(pawn_filtered_board.king).to eql({'black' => f6_b_king, 'white' => h3_w_king})
      end
    end
  end
end