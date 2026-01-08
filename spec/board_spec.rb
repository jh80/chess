# frozen_string_literal: true

require_relative '../lib/board'
require_relative '../lib/filtered_board'
describe Board do
  describe '#get_move' do
    subject(:board_move) { described_class.new }
    let(:player) { Player.new('White', 'white') }
    before do
      allow(board_move).to receive(:puts).with(player.name + board_move.instance_variable_get(:@messages)[:turn_prompt])
    end
    context 'when the entered move is on board' do
      it 'returns a move array' do
        allow(board_move).to receive(:gets).and_return('a2 a4')
        expect(board_move.get_move(player)).to eql(['a2', 'a4'])
      end
    end
    context 'when the entered move is off format from extra spaces (before, inbetween, and after)' do
      it 'returns a properly formated move array' do
        allow(board_move).to receive(:gets).and_return(' b4  b7   ')
        expect(board_move.get_move(player)).to eql(['b4','b7'])
      end
      it 'returns an array with length 2' do
        allow(board_move).to receive(:gets).and_return(' b4  b7   ')
        expect(board_move.get_move(player).length).to eql(2)
      end
    end
    context 'when the move is incomplete and improperly formated with no spaces' do
      it 'returns an array with a length of 1' do
        allow(board_move).to receive(:gets).and_return('a4')
        expect(board_move.get_move(player).length).to eql(1)
      end
    end
    context 'when the move is three groups of characters divided by spaces' do
      it 'returns an array with a length of 3' do
        allow(board_move).to receive(:gets).and_return('df s9 l')
        expect(board_move.get_move(player).length).to eql(3)
      end
    end
  end

  describe '#execute_move' do
    context 'when move is on board and in format' do
      subject(:board_exec_form) {described_class.new}
      let(:player) {instance_double(Player, color: 'white')}
      let(:player2) {instance_double(Player, color: 'black')}
      let(:pawn_a) {instance_double(Pawn, icon: '♙', location: 'a2', color: 'white')}
      let(:pawn_g) {instance_double(Pawn, icon: '♙', location: 'g2', color: 'white')}
      let(:filtered_board) {instance_double(FilteredBoard)}
      before do
        board_exec_form.instance_variable_set(:@squares, { 
          'a' => {'1' => ' ', '2' => pawn_a, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => pawn_g, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })
        # This could be extraneous with stub for in_check?
        board_exec_form.instance_variable_set(:@in_play, { 'black' => [], 'white' => [pawn_a, pawn_g]})
        
        allow(pawn_a).to receive(:location=)
        allow(pawn_g).to receive(:location=)
        allow(FilteredBoard).to receive(:new).and_return(filtered_board)
        allow(board_exec_form).to receive(:in_check?).with('white', filtered_board).and_return(false)
      end

      context 'when coordinates are lowercase' do
        let(:move) {['a2', 'a4']}
        before do
          allow(player2).to receive(:enp_pawns=).with([])
          allow(pawn_a).to receive(:find_move_type).and_return(:dbl)
          allow(pawn_a).to receive(:mark_enp_pawns).with('a4', board_exec_form).and_return([])
          allow(player).to receive(:opponent).and_return(player2)
        end
        it 'changes the icon in the move-to sq indicated by move-to to the icon in move-from sq' do
          move_to_col = move[1][0]
          move_to_row = move[1][1]

          expect {board_exec_form.execute_move(move, player)}.to change { board_exec_form.squares[move_to_col][move_to_row] }.from(' ').to(pawn_a)
        end
        it 'makes the move-from square blank' do 
          move_from_col = move[0][0]
          move_from_row = move[0][1]
          expect {board_exec_form.execute_move(move, player)}.to change { board_exec_form.squares[move_from_col][move_from_row] }.from(pawn_a).to(' ')
        end
        it 'sends message to change the location varilable of the piece moved' do
          expect(pawn_a).to receive(:location=).with('a4')
          board_exec_form.execute_move(move, player)
        end
        it 'returns true' do
          expect(board_exec_form.execute_move(move, player)).to eql(0)
        end        
      end
      context 'when coordinates are uppercase' do
        let(:move) {['G2', 'G3']}
        before do
          allow(pawn_g).to receive(:find_move_type).and_return(:standard)
        end
        it 'changes the icon in the move-to sq indicated by move-to to the icon in move-from sq' do
          move_to_col = move[1][0].downcase
          move_to_row = move[1][1].downcase
          expect {board_exec_form.execute_move(move, player)}.to change { board_exec_form.squares[move_to_col][move_to_row] }.from(' ').to(pawn_g)
        end
        it 'makes the move-from square blank' do 
          move_from_col = move[0][0].downcase
          move_from_row = move[0][1].downcase
          expect {board_exec_form.execute_move(move, player)}.to change { board_exec_form.squares[move_from_col][move_from_row] }.from(pawn_g).to(' ')
        end
        it 'sends message to change the location varilable of the piece moved' do
          expect(pawn_g).to receive(:location=).with('g3')
          board_exec_form.execute_move(move, player)
        end
        it 'returns true' do
          expect(board_exec_form.execute_move(move, player)).to eql(0)
        end       
      end
    end
    
    context 'when move-from has the other player\'s piece there' do
      subject(:board_exec_color) {described_class.new}
      let(:player) {instance_double(Player, color: 'white')}
      let(:pawn) {instance_double(Pawn, icon: '♟', location: 'd2', color: 'black')}
      let(:move) {['d2', 'd3']}
      before do
        board_exec_color.instance_variable_set(:@squares, { 
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => pawn, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })
          allow(pawn).to receive(:location=)
      end
      it 'does not change the icon in the move-to sq indicated by move-to to the icon in move-from sq' do
        move_to_col = move[1][0]
        move_to_row = move[1][1]
        expect { board_exec_color.execute_move(move, player) }.not_to change { board_exec_color.squares[move_to_col][move_to_row] }
      end
      it 'does not change the move-from square' do 
        move_from_col = move[0][0]
        move_from_row = move[0][1]
        expect {board_exec_color.execute_move(move, player)}.not_to change { board_exec_color.squares[move_from_col][move_from_row] }
      end
      it 'does not send a message to change the location varilable of the piece moved' do
        expect(pawn).not_to receive(:location=).with('d3')
        board_exec_color.execute_move(move, player)       
      end
      it 'returns :not_your_piece' do
        expect(board_exec_color.execute_move(move, player)).to eql(:not_your_piece)
      end
    end
    context 'when move is invalid in some way' do
      subject(:board_exec_nob) {described_class.new}
      let(:player) {instance_double(Player, color: 'white')}
      let(:pawn) {instance_double(Pawn, icon: '♙', location: 'e4', color: 'white')}
      before do
        board_exec_nob.instance_variable_set(:@squares, { 
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => pawn, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })
        allow(pawn).to receive(:location=)
      end
      context 'when move-to sq is not on board' do
        let(:move) {['e4', 'd9']}
        it 'does not change move-from sq' do
          move_from = move[0]
          expect { board_exec_nob.execute_move(move, player) }.not_to change { board_exec_nob.squares[move_from[0]][move_from[1]] }
        end
        it 'does not change move-from piece location' do # CHANGE TO DOES NOT SEND CHANGE?
          move_from = move[0]
          expect { board_exec_nob.execute_move(move, player) }.not_to change { board_exec_nob.squares[move_from[0]][move_from[1]].location }
        end
        it 'returns :not_on_board' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:not_on_board)
        end
      end
      context 'when move-from is not on board' do
        let(:move) {['j4', 'a2']}
        it 'does not change move-to sq' do
          move_to = move[1]
          expect { board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_to[0]][move_to[1]]}
        end
        it 'does not send message to change a location of a piece <--ACTUALLY JUST A PAWN' do
          expect(pawn).not_to receive(:location=)
          board_exec_nob.execute_move(move, player)
        end
        it 'returns :not_on_board' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:not_on_board)
        end
      end
      context 'when move-to sq is too many figures' do
        let(:move) {['e4', 'e55']}
        it 'does not change move-to' do
          move_to = move[1]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_to[0]][move_to[1]]}
        end
        it 'does not change move-from' do
          move_from = move[0]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_from[0]][move_from[1]]}
        end
        it 'does not send message to piece in move-to to update location' do
          expect(pawn).not_to receive(:location=)
          board_exec_nob.execute_move(move, player)
        end
        it 'returns :not_on_board' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:not_on_board)
        end
      end
      context 'when move-from sq is too many figures' do
        let(:move) {['e46', 'e5']}
        it 'does not change move-to' do
          move_to = move[1]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_to[0]][move_to[1]]}
        end
        it 'does not change move-from' do
          move_from = move[0]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_from[0]][move_from[1]]}
        end
        it 'does not send message to piece in move-to to update location' do
          expect(pawn).not_to receive(:location=)
          board_exec_nob.execute_move(move, player)
        end
        it 'returns :not_on_board' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:not_on_board)
        end        
      end
      context 'when move-to is one long' do
        let(:move) {['e4', 'e']}
        it 'does not change move-to' do
          move_to = move[1]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_to[0]][move_to[1]]}
        end
        it 'does not change move-from' do
          move_from = move[0]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_from[0]][move_from[1]]}
        end
        it 'does not send message to piece in move-to to update location' do
          expect(pawn).not_to receive(:location=)
          board_exec_nob.execute_move(move, player)
        end
        it 'returns :not_on_board' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:not_on_board)
        end           
      end
      context 'when move-from is one long' do
        let(:move) {['e', 'e5']}
        it 'does not change move-to' do
          move_to = move[1]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_to[0]][move_to[1]]}
        end
        it 'does not change move-from' do
          move_from = move[0]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_from[0]][move_from[1]]}
        end
        it 'does not send message to piece in move-to to update location' do
          expect(pawn).not_to receive(:location=)
          board_exec_nob.execute_move(move, player)
        end
        it 'returns :not_on_board' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:not_on_board)
        end           
      end
      context 'when move is too many elements' do
        let(:move) {['e4', 'e5', 'b2']}
        it 'does not change move-to' do
          move_to = move[1]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_to[0]][move_to[1]]}
        end
        it 'does not change move-from' do
          move_from = move[0]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_from[0]][move_from[1]]}
        end
        it 'does not send message to piece in move-to to update location' do
          expect(pawn).not_to receive(:location=)
          board_exec_nob.execute_move(move, player)
        end
        it 'returns :improper_format' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:improper_format)
        end           
      end
      context 'when move is one element' do
        let(:move) {['e4']}
        it 'does not call method to update for move' do
          expect(board_exec_nob).not_to receive(:update_for_move)
          board_exec_nob.execute_move(move,player)
        end
        it 'does not change move-from' do
          move_from = move[0]
          expect{ board_exec_nob.execute_move(move, player) }.not_to change {board_exec_nob.squares[move_from[0]][move_from[1]]}
        end
        it 'does not send message to piece in move-to to update location' do
          expect(pawn).not_to receive(:location=)
          board_exec_nob.execute_move(move, player)
        end
        it 'returns :improper_format' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:improper_format)
        end           
      end
      context 'when move is blank' do
        let(:move) {[]}

        it 'does not call method to update for move' do
          expect(board_exec_nob).not_to receive(:update_for_move)
          board_exec_nob.execute_move(move, player)
        end
        it 'does not send message to piece in move-to to update location' do
          expect(pawn).not_to receive(:location=)
          board_exec_nob.execute_move(move, player)
        end
        it 'returns :improper_format' do
          expect(board_exec_nob.execute_move(move, player)).to eql(:improper_format)
        end           
      end  
    end
    
    context 'when move-from sq has no piece there to move' do
      subject(:board_exec_no_piece) {described_class.new}
      let(:player) {instance_double(Player, color: 'white')}
      let(:pawn) {instance_double(Pawn, icon: '♙', location: 'e4', color: 'white')}
      let(:move) {['a2', 'a3']}
      before do
        board_exec_no_piece.instance_variable_set(:@squares, { 
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => pawn, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })
        allow(pawn).to receive(:location=)    
      end
      it 'does not send message to update for move' do
        expect(board_exec_no_piece).not_to receive(:update_for_move)
        board_exec_no_piece.execute_move(move, player)
      end
      it 'does not change move-to' do
        move_to = move[1]
        expect{ board_exec_no_piece.execute_move(move, player) }.not_to change {board_exec_no_piece.squares[move_to[0]][move_to[1]]}
      end
      it 'does not change move-from' do
        move_from = move[0]
        expect{ board_exec_no_piece.execute_move(move, player) }.not_to change {board_exec_no_piece.squares[move_from[0]][move_from[1]]}
      end
      it 'does not send message to piece in move-to to update location' do
        expect(pawn).not_to receive(:location=)
        board_exec_no_piece.execute_move(move, player)
      end
      it 'returns :not_your_piece' do
        expect(board_exec_no_piece.execute_move(move, player)).to eql(:not_your_piece)
      end
    end
    context 'when move-to sq has another piece there' do
      context 'when the piece is other player\'s' do
        subject(:board_exec_take) {described_class.new}
        let(:player) {instance_double(Player, color: 'white')}
        let(:pawn_f) {instance_double(Pawn, icon: '♟', location: 'f3', color: 'black')}
        let(:pawn_g) {instance_double(Pawn, icon: '♙', location: 'g2', color: 'white')}
        let(:move) {['g2', 'f3']}
        let(:filtered_board) {instance_double(FilteredBoard)}
        before do
          board_exec_take.instance_variable_set(:@squares, { 
            'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'f' => {'1' => ' ', '2' => ' ', '3' => pawn_f, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'g' => {'1' => ' ', '2' => pawn_g, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })
          board_exec_take.instance_variable_set(:@in_play, {
            'black' => [pawn_f],
            'white' => [pawn_g]
          })
          allow(pawn_f).to receive(:location=)
          allow(pawn_g).to receive(:location=)
          allow(pawn_g).to receive(:find_move_type).and_return(:standard)
          allow(FilteredBoard).to receive(:new).and_return(filtered_board)
          allow(board_exec_take).to receive(:in_check?).with('white', filtered_board).and_return(false)
        end
        it 'makes move-from sq blank' do
          move_from_col = move[0][0]
          move_from_row = move[0][1]
          expect {board_exec_take.execute_move(move, player)}.to change { board_exec_take.squares[move_from_col][move_from_row] }.from(pawn_g).to(' ')
        end
        it 'changes move-to sq to piece that was in move-from' do
          move_to_col = move[1][0]
          move_to_row = move[1][1]
          expect {board_exec_take.execute_move(move, player)}.to change { board_exec_take.squares[move_to_col][move_to_row] }.from(pawn_f).to(pawn_g)
        end
        it 'sends message to change the location varilable of the piece moved' do
          expect(pawn_g).to receive(:location=).with('f3')
          board_exec_take.execute_move(move, player)
        end
        it 'sends message to piece originally in move-to become nil' do
          expect(pawn_f).to receive(:location=).with(nil)
          board_exec_take.execute_move(move, player)
        end  
        
        # it 'takes piece out of correct color in_play_[color] variable' do
        #   expect(board_exec_take).to receive(:untrack_out_of_play).with(pawn_f)
        #   board_exec_take.execute_move(move, player)
        # end
        
        it 'changes in_play[color]' do
          expect {board_exec_take.execute_move(move, player)}.to change {board_exec_take.in_play['black']}.from([pawn_f]).to([])
        end
      end
      context 'when the piece is your own piece' do
        subject(:board_exec_my_piece) {described_class.new}
        let(:player) {instance_double(Player, color: 'white')}
        let(:pawn_f) {instance_double(Pawn, icon: '♙', location: 'f3', color: 'white')}
        let(:pawn_g) {instance_double(Pawn, icon: '♙', location: 'g2', color: 'white')}
        let(:move) {['g2', 'f3']}
        before do
          board_exec_my_piece.instance_variable_set(:@squares, { 
            'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'f' => {'1' => ' ', '2' => ' ', '3' => pawn_f, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'g' => {'1' => ' ', '2' => pawn_g, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            })
          allow(pawn_f).to receive(:location=)
          allow(pawn_g).to receive(:location=)
        end
        it 'does not send message to update for move' do
          expect(board_exec_my_piece).not_to receive(:update_for_move)
          board_exec_my_piece.execute_move(move, player)
        end
        it 'does not change move-to' do
          move_to = move[1]
          expect{ board_exec_my_piece.execute_move(move, player) }.not_to change {board_exec_my_piece.squares[move_to[0]][move_to[1]]}
        end
        it 'does not change move-from' do
          move_from = move[0]
          expect{ board_exec_my_piece.execute_move(move, player) }.not_to change {board_exec_my_piece.squares[move_from[0]][move_from[1]]}
        end
        it 'does not send message to piece in move-to to update location' do
          expect(pawn_f).not_to receive(:location=)
          board_exec_my_piece.execute_move(move, player)
        end
        it 'does not send message to piece in move-from to update location' do
          expect(pawn_g).not_to receive(:location=)
          board_exec_my_piece.execute_move(move, player)
        end
        it 'returns :no_taking_your_piece' do
          expect(board_exec_my_piece.execute_move(move, player)).to eql(:no_taking_your_piece)
        end
      end
    end
    context 'when move-to is not accessible by move-from piece' do
      subject(:board_unavailable_move) {described_class.new}
      context 'when player is white, and piece is starting sq knight' do
        let(:player_unav_move) {instance_double(Player, color: 'white')}
        it 'returns :move_not_accessible_to_piece' do
          not_available_move = ['g1', 'h4']
          expect(board_unavailable_move.execute_move(not_available_move, player_unav_move)).to eql(:move_not_accessible_to_piece)
        end        
      end
      context 'when player is black, and piece is starting sq knight' do
        let(:player_unav_move) {instance_double(Player, color: 'black')}
        it 'returns :move_not_accessible_to_piece' do
          not_available_move = ['g8', 'h4']
          expect(board_unavailable_move.execute_move(not_available_move, player_unav_move)).to eql(:move_not_accessible_to_piece)
        end        
      end

    end
    context 'when move-to is accessible by move-from piece' do
      subject(:board_available_move) {described_class.new}
      let(:filtered_board) {instance_double(FilteredBoard)}
      context 'when player is white, and piece is starting sq knight' do
        let(:player_av_move) {instance_double(Player, color: 'white')}
        it 'returns 0' do
          allow(FilteredBoard).to receive(:new).and_return(filtered_board)
          allow(board_available_move).to receive(:in_check?).with(player_av_move.color, filtered_board).and_return(false)

          available_move = ['g1', 'h3']
          expect(board_available_move.execute_move(available_move, player_av_move)).to eql(0)
        end        
      end
      context 'when player is black and piece is starting sq pawn' do
        let(:player_av_move) {instance_double(Player, color: 'black')}
        let(:player2_av_move) {instance_double(Player)}
        let(:b7_b_pawn) {instance_double(Pawn)}
        it 'returns 0' do
          allow(FilteredBoard).to receive(:new).and_return(filtered_board)
          allow(board_available_move).to receive(:in_check?).with(player_av_move.color, filtered_board).and_return(false)
          allow(board_available_move).to receive(:sq).with('b7').and_return(b7_b_pawn)
          allow(board_available_move).to receive(:sq).with('b5').and_return(' ')
          allow(b7_b_pawn).to receive(:find_move_type).and_return(:dbl)
          allow(b7_b_pawn).to receive(:mark_enp_pawns).with('b5', board_available_move).and_return([])
          allow(player_av_move).to receive(:opponent).and_return(player2_av_move)
          allow(player2_av_move).to receive(:enp_pawns=).with([])
          available_move = ['b7', 'b5']
          expect(board_available_move.execute_move(available_move, player_av_move)).to eql(0)
        end        
      end

    end
    context 'when move would put player in check' do
      subject(:board_exec_check) {described_class.new}
      let(:player_w) {instance_double(Player, color: 'white')}
      let(:player_b) {instance_double(Player, color: 'black')}

      let(:g6_b_queen) {instance_double(Queen, color: 'black', location: 'g6', find_moves: ['g1', 'g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'h6', 'f6', 'h5', 'h7', 'f7', 'e8'])}
      let(:e6_b_king) {instance_double(King, color: 'black', location: 'e6', find_moves: ['e5', 'd5', 'd6', 'd7', 'e7', 'f7', 'f6'])}
      let(:f5_b_rook) {instance_double(Rook, color: 'black', location: 'f5', find_moves: ['f3', 'f4', 'f6', 'f7', 'f8', 'a5', 'b5', 'c5', 'd5', 'e5', 'g5', 'h5'])}
      let(:c6_b_bishop) {instance_double(Bishop, color: 'black', location: 'c6', find_moves: ['a4', 'b5', 'd7', 'e8', 'e4', 'd5', 'b7', 'a8'])}      
  
      let(:e4_w_pawn) {instance_double(Pawn, color: 'white', location: 'e4', find_moves: ['e5', 'f5'])}
      let(:f3_w_king) {instance_double(King, color: 'white', location: 'f3', find_moves: ['f4', 'g4', 'g3', 'g2', 'f2', 'e2'])}
      let(:a5_w_rook) {instance_double(Rook, color: 'white', location: 'a5', find_moves: ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a5', 'b5', 'c5', 'd5', 'e5', 'f5'])}    
      
      before do
        board_exec_check.instance_variable_set(:@squares, { 
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => a5_w_rook, '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => c6_b_bishop, '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => e4_w_pawn, '5' => ' ', '6' => e6_b_king, '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => f3_w_king, '4' => ' ', '5' => f5_b_rook, '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => g6_b_queen, '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })
        board_exec_check.instance_variable_set(:@in_play, {
          'black' => [c6_b_bishop, e6_b_king, f5_b_rook, g6_b_queen],
          'white' => [a5_w_rook, e4_w_pawn, f3_w_king]
        })
        board_exec_check.instance_variable_set(:@king, {'black' => e6_b_king, 'white' => f3_w_king})

        allow(f3_w_king).to receive(:location=)
        allow(e6_b_king).to receive(:location=)
        allow(f3_w_king).to receive(:find_move_type).with('g4', board_exec_check).and_return(:standard)
        allow(f3_w_king).to receive(:find_move_type).with('e3', board_exec_check).and_return(:standard)
        allow(e6_b_king).to receive(:find_move_type).with('d5', board_exec_check).and_return(:standard)
      end
      context 'when white king is moving to stay in check' do
        let(:mock_king) {instance_double(King, location: 'g4', color: 'white')}
        let(:f3g4_mock_board) {instance_double(FilteredBoard,
          in_play: { 'black' => [c6_b_bishop, e6_b_king, f5_b_rook, g6_b_queen], 'white' => [a5_w_rook, e4_w_pawn, f3_w_king]},
          king: {'white' => mock_king}
          )}
        before do
          allow(FilteredBoard).to receive(:new).with(board_exec_check, 'f3', 'g4', :standard).and_return(f3g4_mock_board)
          allow(f3g4_mock_board).to receive(:sq).with('g4').and_return(f3_w_king)
        end        
        it 'returns :would_put_mover_in_check' do
          expect(board_exec_check.execute_move(['f3', 'g4'], player_w)).to eql(:would_put_mover_in_check)
        end
      end
      context 'when white king moves out of check' do
        let(:mock_king) {instance_double(King, location: 'e3', color: 'white')}
        let(:f3e3_mock_board) {instance_double(FilteredBoard,
          in_play: { 'black' => [c6_b_bishop, e6_b_king, f5_b_rook, g6_b_queen], 'white' => [a5_w_rook, e4_w_pawn, f3_w_king]},
          king: {'white' => mock_king}
        )}
        before do
          allow(FilteredBoard).to receive(:new).with(board_exec_check, 'f3', 'e3', :standard).and_return(f3e3_mock_board)
          allow(f3e3_mock_board).to receive(:sq).with('e3').and_return(f3_w_king)
        end
        it 'returns 0' do
          expect(board_exec_check.execute_move(['f3', 'e3'], player_w)).to eql(0)
        end
      end
      context 'when black king is moving to stay in check' do
        let(:mock_king) {instance_double(King, location: 'd5', color: 'black')}
        let(:e6d5_mock_board) {instance_double(FilteredBoard,
          in_play: { 'black' => [c6_b_bishop, e6_b_king, f5_b_rook, g6_b_queen], 'white' => [a5_w_rook, e4_w_pawn, f3_w_king]},
          king: {'black' => mock_king}
        )}
        before do
          allow(FilteredBoard).to receive(:new).with(board_exec_check, 'e6', 'd5', :standard).and_return(e6d5_mock_board)
          allow(e6d5_mock_board).to receive(:sq).with('d5').and_return(e6_b_king)
        end        
        it 'returns :would_put_mover_in_check' do
          expect(board_exec_check.execute_move(['e6', 'd5'], player_b)).to eql(:would_put_mover_in_check)
        end
      end
    end
    context 'when move is a double move' do
      let(:move) {['f7', 'f5']}
      let(:player1) {instance_double(Player, color: 'white')}
      let(:player2) {instance_double(Player, color: 'black')}
      let(:f7_b_pawn) {instance_double(Pawn, color: 'black')}
      context 'when move_to has one pawn to the side' do
        subject(:board_exec_dbl) {described_class.new}
        let(:e5_w_pawn) {instance_double(Pawn, color: 'white')}
        before do
          board_exec_dbl.instance_variable_set(
            :@squares, { 
              'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => e5_w_pawn, '6' => ' ', '7' => ' ', '8' => ' '},
              'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => f7_b_pawn, '8' => ' '},
              'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            }
          )
          board_exec_dbl.instance_variable_set( :@in_play, {'black' => [f7_b_pawn], 'white' => [e5_w_pawn]})
          allow(player2).to receive(:opponent).and_return(player1)
          allow(Player).to receive(:new).with('White', 'white').and_return(player1)
          allow(Player).to receive(:new).with('Black', 'black').and_return(player2)
          allow(player1).to receive(:enp_pawns=).with([e5_w_pawn])
          allow(f7_b_pawn).to receive(:location=)
          allow(f7_b_pawn).to receive(:find_move_type).and_return(:dbl)
          allow(f7_b_pawn).to receive(:mark_enp_pawns).and_return([e5_w_pawn])
          allow(e5_w_pawn).to receive(:find_moves).and_return(['e6', 'e7'])
        end
        it 'sends a message to enp Pawn to update enp instance variable' do
          expect(f7_b_pawn).to receive(:mark_enp_pawns).with(move[1], board_exec_dbl)
          board_exec_dbl.execute_move(move, player2)
        end
        it 'send a message to opponent Player to track enp pawns' do
          expect(player1).to receive(:enp_pawns=).with([e5_w_pawn])
          board_exec_dbl.execute_move(move, player2)
        end
      end
      context 'when move_to has a pawn on either side' do
        subject(:board_exec_dbl) {described_class.new}
        let(:e5_w_pawn) {instance_double(Pawn, color: 'white', find_moves: ['e6'])}
        let(:g5_w_pawn) {instance_double(Pawn, color:'white', find_moves: ['g6'])}
        before do
          board_exec_dbl.instance_variable_set(
            :@squares, { 
              'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => e5_w_pawn, '6' => ' ', '7' => ' ', '8' => ' '},
              'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => f7_b_pawn, '8' => ' '},
              'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => g5_w_pawn, '6' => ' ', '7' => ' ', '8' => ' '},
              'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            }
          )
          board_exec_dbl.instance_variable_set(
            :@in_play, {
              'black' => [f7_b_pawn],
              'white' => [e5_w_pawn, g5_w_pawn]
            })
          allow(player2).to receive(:opponent).and_return(player1)
          allow(Player).to receive(:new).with('White', 'white').and_return(player1)
          allow(Player).to receive(:new).with('Black', 'black').and_return(player2)
          allow(player1).to receive(:enp_pawns=).with([e5_w_pawn, g5_w_pawn])
          allow(f7_b_pawn).to receive(:location=)
          allow(f7_b_pawn).to receive(:find_move_type).and_return(:dbl)
          allow(f7_b_pawn).to receive(:mark_enp_pawns).and_return([e5_w_pawn, g5_w_pawn])
          allow(f7_b_pawn).to receive(:find_moves).and_return(['f6', 'f5'])
        end
        it 'sends a message to enp Pawn to update enp instance variable' do
          expect(f7_b_pawn).to receive(:mark_enp_pawns).with(move[1], board_exec_dbl)
          board_exec_dbl.execute_move(move, player2)
        end
        it 'send a message to opponent Player to track enp pawns' do
          expect(player1).to receive(:enp_pawns=).with([e5_w_pawn, g5_w_pawn])
          board_exec_dbl.execute_move(move, player2)
        end    
      end
      context 'when move_to has no pieces to the side' do
        subject(:board_exec_dbl) {described_class.new}
        before do
          board_exec_dbl.instance_variable_set(
            :@squares, { 
              'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => f7_b_pawn, '8' => ' '},
              'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            }
          )
          board_exec_dbl.instance_variable_set(
            :@in_play, {
              'black' => [f7_b_pawn],
              'white' => []
            })
          allow(player2).to receive(:opponent).and_return(player1)
          allow(Player).to receive(:new).with('White', 'white').and_return(player1)
          allow(Player).to receive(:new).with('Black', 'black').and_return(player2)
          allow(player1).to receive(:enp_pawns=).with([])
          allow(f7_b_pawn).to receive(:location=)
          allow(f7_b_pawn).to receive(:find_move_type).and_return(:dbl)
          allow(f7_b_pawn).to receive(:mark_enp_pawns).and_return([])
          allow(f7_b_pawn).to receive(:find_moves).and_return(['f6', 'f5'])
        end 
        it 'sends a message to enp Pawn to update enp instance variable' do
          expect(f7_b_pawn).to receive(:mark_enp_pawns).with(move[1], board_exec_dbl)
          board_exec_dbl.execute_move(move, player2)
        end
        it 'does not send a message to opponent Player to track enp pawns' do
          expect(player1).not_to receive(:enp_pawns=)
          board_exec_dbl.execute_move(move, player2)
        end   
      end
    end
    context 'when move is en passant' do
      subject(:board_enp) {described_class.new}
      let(:player2) {instance_double(Player, color: 'black')}
      let(:e4_b_pawn) {instance_double(Pawn, location: 'e4', color: 'black', enp: {move_to: 'f3', take: 'f4'})}
      let(:f4_w_pawn) {instance_double(Pawn, location: 'f4', color: 'white')}
      let(:filtered_board_enp) {instance_double(FilteredBoard)}
      before do
        allow(e4_b_pawn).to receive(:find_move_type).and_return(:enp)
        allow(f4_w_pawn).to receive(:find_moves).and_return(['f5'])
        allow(f4_w_pawn).to receive(:location=).with(nil)
        allow(e4_b_pawn).to receive(:location=).with('f3')
        board_enp.instance_variable_set(:@squares, { 
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => e4_b_pawn, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => f4_w_pawn, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })      
        board_enp.instance_variable_set(:@in_play, {'black' => [e4_b_pawn], 'white' => [f4_w_pawn]})
      end
      it 'sends message to change board location of the pawn' do
        move = ['e4', 'f3']
        expect(f4_w_pawn).to receive(:location=).with(nil)
        board_enp.execute_move(move, player2)
      end
      it 'takes taken piece off the board' do
        move = ['e4', 'f3']
        board_enp.execute_move(move, player2)
        expect(board_enp.sq('f4')).not_to be f4_w_pawn  
      end
      it 'updates the in_play list' do
        move = ['e4', 'f3']
        board_enp.execute_move(move, player2)
        expect(board_enp.in_play['white']).not_to include(f4_w_pawn)        
      end
      it 'sends message to update location of moving pawn' do
        move = ['e4', 'f3']
        expect(e4_b_pawn).to receive(:location=).with('f3')
        board_enp.execute_move(move, player2) 
      end
    end
    context 'when move is a castle' do
      subject(:board_exec_castle) {described_class.new}
      let(:b_king) {instance_double(King, location: 'e8', color: 'black',
        find_moves: ['d8', 'd7', 'e7', 'f7', 'f8']
        )}
      let(:w_king) {instance_double(King, location: 'e1', color: 'white',
        find_moves: ['d1', 'd2', 'e2', 'f2', 'f1']
        )}
      let(:player1) {instance_double(Player, color: 'white')}
      let(:player2) {instance_double(Player, color: 'black', opponent: player1)}
      let(:long_b_rook) {instance_double(Rook, location: 'a8', color: 'black', has_moved: false,
        find_moves: ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'b8', 'c8', 'd8']
        )}
      let(:short_b_rook) {instance_double(Rook, location: 'h8', color: 'black', has_moved: false,
        find_moves: ['h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'h7', 'g8', 'f8']
        )}
      let(:long_w_rook) {instance_double(Rook, location: 'a1', color: 'white', has_moved: false,
        find_moves: ['a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'b1', 'c1', 'd1']
        )}
      let(:short_w_rook) {instance_double(Rook, location: 'h1', color: 'white', has_moved: false,
        find_moves: ['h8', 'h2', 'h3', 'h4', 'h5', 'h6', 'h7', 'g1', 'f1']
        )}

      let(:filt_board_cast) {instance_double(FilteredBoard, in_play: board_exec_castle.in_play,
        king: board_exec_castle.king
        )}
      before do
        board_exec_castle.instance_variable_set(:@squares, { 
          'a' => {'1' => long_w_rook, '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => long_b_rook},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => w_king, '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => b_king},
          'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'h' => {'1' => short_w_rook, '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => short_b_rook},
        })
        board_exec_castle.instance_variable_set(:@in_play, {
          'black' => [long_b_rook, b_king, short_b_rook], 'white' => [long_w_rook, w_king, short_w_rook]
        })
        board_exec_castle.instance_variable_set(:@king, {
          'black' => b_king, 'white' => w_king
        })
        player1.instance_variable_set(:@opponent, player2)
        b_king.instance_variable_set(:@has_moved, false)
        w_king.instance_variable_set(:@has_moved, false)

        allow(FilteredBoard).to receive(:new).and_return(filt_board_cast)
        allow(b_king).to receive(:get_rook_coords).with('c8').and_return('a8')
        allow(b_king).to receive(:get_rook_coords).with('g8').and_return('h8')
        allow(w_king).to receive(:get_rook_coords).with('c1').and_return('a1')
        allow(w_king).to receive(:get_rook_coords).with('g1').and_return('h1')

        allow(b_king).to receive(:location=)
        allow(w_king).to receive(:location=)
        allow(long_b_rook).to receive(:location=)
        allow(short_b_rook).to receive(:location=)
        allow(long_w_rook).to receive(:location=)
        allow(short_w_rook).to receive(:location=)
      end
      context 'when king is black' do
        context 'when long castling' do
          let(:move) {['e8', 'c8']}
          before do
            allow(b_king).to receive(:find_move_type).with('c8', board_exec_castle).and_return(:castle)
          end
          it 'black king receives message to change location with "c8"' do
            expect(b_king).to receive(:location=).with('c8')
            board_exec_castle.execute_move(move, player2)
          end
          it 'long white rook receives message to change location with "d8"' do
            expect(long_b_rook).to receive(:location=).with('d8')
            board_exec_castle.execute_move(move, player2)
          end
          it 'changes the contents of the e8 square' do
            expect{board_exec_castle.execute_move(move, player2)}.to change{board_exec_castle.sq('e8')}.from(b_king).to(' ')
          end
          it 'changes the contents of the a8 square' do
            expect{board_exec_castle.execute_move(move, player2)}.to change{board_exec_castle.sq('a8')}.from(long_b_rook).to(' ')
          end
          it 'changes the contents of the c8 square' do
            expect{board_exec_castle.execute_move(move, player2)}.to change{board_exec_castle.sq('c8')}.from(' ').to(b_king)
          end
          it 'changes the contents of the d8 square' do
            expect{board_exec_castle.execute_move(move, player2)}.to change{board_exec_castle.sq('d8')}.from(' ').to(long_b_rook)
          end
        end
        context 'when short castling' do
          let(:move) {['e8', 'g8']}
          before do
            allow(b_king).to receive(:find_move_type).with('g8', board_exec_castle).and_return(:castle)
          end
          it 'black king receives message to change location with "g8"' do
            expect(b_king).to receive(:location=).with('g8')
            board_exec_castle.execute_move(move, player2)
          end
          it 'short black rook receives message to change location with "f8"' do
            expect(short_b_rook).to receive(:location=).with('f8')
            board_exec_castle.execute_move(move, player2)
          end
          it 'changes the contents of the e8 square' do
            expect{board_exec_castle.execute_move(move, player2)}.to change{board_exec_castle.sq('e8')}.from(b_king).to(' ')
          end
          it 'changes the contents of the h8 square' do
            expect{board_exec_castle.execute_move(move, player2)}.to change{board_exec_castle.sq('h8')}.from(short_b_rook).to(' ')
          end
          it 'changes the contents of the g8 square' do
            expect{board_exec_castle.execute_move(move, player2)}.to change{board_exec_castle.sq('g8')}.from(' ').to(b_king)
          end
          it 'changes the contents of the f8 square' do
            expect{board_exec_castle.execute_move(move, player2)}.to change{board_exec_castle.sq('f8')}.from(' ').to(short_b_rook)
          end          
        end
      end
      context 'when king is white' do
        context 'when long castling' do
          let(:move) {['e1', 'c1']}
          before do
            allow(w_king).to receive(:find_move_type).with('c1', board_exec_castle).and_return(:castle)
          end
          it 'white king receives message to change location with "c8"' do
            expect(w_king).to receive(:location=).with('c1')
            board_exec_castle.execute_move(move, player1)
          end
          it 'white long rook receives message to change location with "d1"' do
            expect(long_w_rook).to receive(:location=).with('d1')
            board_exec_castle.execute_move(move, player1)
          end
          it 'changes the contents of the e1 square' do
            expect{board_exec_castle.execute_move(move, player1)}.to change{board_exec_castle.sq('e1')}.from(w_king).to(' ')
          end
          it 'changes the contents of the a1 square' do
            expect{board_exec_castle.execute_move(move, player1)}.to change{board_exec_castle.sq('a1')}.from(long_w_rook).to(' ')
          end
          it 'changes the contents of the c1 square' do
            expect{board_exec_castle.execute_move(move, player1)}.to change{board_exec_castle.sq('c1')}.from(' ').to(w_king)
          end
          it 'changes the contents of the d1 square' do
            expect{board_exec_castle.execute_move(move, player1)}.to change{board_exec_castle.sq('d1')}.from(' ').to(long_w_rook)
          end          
        end
        context 'when short castling' do
          let(:move) {['e1', 'g1']}
          before do
            allow(w_king).to receive(:find_move_type).with('g1', board_exec_castle).and_return(:castle)
          end
          it 'white king receives message to change location with "g1"' do
            expect(w_king).to receive(:location=).with('g1')
            board_exec_castle.execute_move(move, player1)
          end
          it 'short white rook receives message to change location with "f1"' do
            expect(short_w_rook).to receive(:location=).with('f1')
            board_exec_castle.execute_move(move, player1)
          end
          it 'changes the contents of the e1 square' do
            expect{board_exec_castle.execute_move(move, player1)}.to change{board_exec_castle.sq('e1')}.from(w_king).to(' ')
          end
          it 'changes the contents of the h1 square' do
            expect{board_exec_castle.execute_move(move, player1)}.to change{board_exec_castle.sq('h1')}.from(short_w_rook).to(' ')
          end
          it 'changes the contents of the g1 square' do
            expect{board_exec_castle.execute_move(move, player1)}.to change{board_exec_castle.sq('g1')}.from(' ').to(w_king)
          end
          it 'changes the contents of the f1 square' do
            expect{board_exec_castle.execute_move(move, player1)}.to change{board_exec_castle.sq('f1')}.from(' ').to(short_w_rook)
          end        
        end
      end      
    end
    context 'when move is a promotion' do
      subject(:board_promotion) {described_class.new}
      let(:player2) {instance_double(Player, color: 'black')}
      let(:player1) {instance_double(Player, color: 'white')}
      context 'when pawn is black' do
        let(:c2_b_promo_pawn) {instance_double(Pawn, location: 'c2', color: 'black')}
        let(:g8_b_king) {instance_double(King, location: 'g8', color: 'black', class: King)}
        let(:h3_w_king) {instance_double(King, location: 'h3', color: 'white', class: King, find_moves: ['f2', 'f3', 'f4', 'g2', 'g4', 'h2', 'h3', 'h4'])}
        let(:b_queen) {instance_double(Queen, location: 'c1', color: 'black')}
        let(:filtered_promo) {instance_double(FilteredBoard, 
          in_play: {'white' => [h3_w_king]},
          king: {'black' => g8_b_king, 'white' => h3_w_king}
        )}
        context 'when promoting to queen' do
          promo_move = ['c2', 'c1']
          before do 
            allow(board_promotion).to receive(:gets).and_return('Q')
            board_promotion.instance_variable_set(:@squares, { 
              'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'c' => {'1' => ' ', '2' => c2_b_promo_pawn, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => g8_b_king},
              'h' => {'1' => ' ', '2' => ' ', '3' => h3_w_king, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            })
            board_promotion.instance_variable_set(:@in_play, {
              'black' => [c2_b_promo_pawn, g8_b_king], 'white' => [h3_w_king]
            })
            board_promotion.instance_variable_set(:@king, {
              'black' => g8_b_king, 'white' => h3_w_king
            })
            allow(Queen).to receive(:new).with('c1', 'black').and_return(b_queen)
            allow(c2_b_promo_pawn).to receive(:find_move_type).with(promo_move[1], board_promotion).and_return(:promotion)
            allow(c2_b_promo_pawn).to receive(:location=).with('c1')
            allow(FilteredBoard).to receive(:new).with(board_promotion, promo_move[0], promo_move[1], :promotion).and_return(filtered_promo)
            allow(b_queen).to receive(:has_moved=).with(true)
          end
          it 'adds queen to in_play list and takes out queen' do
            expect{board_promotion.execute_move(promo_move, player2)}.to change{board_promotion.in_play['black']}.from([c2_b_promo_pawn, g8_b_king]).to([g8_b_king, b_queen])
          end
          it 'puts queen in the sq on the board' do
            expect{board_promotion.execute_move(promo_move, player2)}.to change{board_promotion.sq(promo_move[1])}.from(' ').to(b_queen)
          end
          it 'calls for the queen\'s has_moved status to be true' do
            expect(b_queen).to receive(:has_moved=).with(true)
            board_promotion.execute_move(promo_move, player2)
          end
          it 'takes promoted pawn off of board' do
            expect{board_promotion.execute_move(promo_move, player2)}.to change{board_promotion.sq(promo_move[0])}.from(c2_b_promo_pawn).to(' ')
          end
        end
      end
      context 'when pawn is white' do
        let(:g7_w_promo_pawn) {instance_double(Pawn, location: 'g7', color: 'white')}
        let(:f1_w_king) {instance_double(King, location: 'f1', color: 'white', class: King)}
        let(:b5_b_king) {instance_double(King, location: 'b5', color: 'black', class: King, find_moves: ['a4', 'a5', 'a6', 'b4', 'b6', 'c4', 'c5', 'c6'])}
        context 'when taking when getting to promotion rank' do
          let(:f8_b_rook) {instance_double(Rook, location: 'f8', color: 'black')}
          let(:filtered_promo) {instance_double(FilteredBoard,
            in_play: {'white' => [g7_w_promo_pawn, f1_w_king], 'black' => [b5_b_king]},
            king: {'black' => b5_b_king, 'white' => f1_w_king}
          )}          
          context 'when promoting to rook' do
            let(:w_rook) {instance_double(Rook, location: 'f8', color: 'white')}
            promo_move = ['g7', 'f8']
            before do 
              allow(board_promotion).to receive(:puts)
              allow(board_promotion).to receive(:gets).and_return('R')
              board_promotion.instance_variable_set(:@squares, { 
                'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
                'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => b5_b_king, '6' => ' ', '7' => ' ', '8' => ' '},
                'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
                'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
                'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
                'f' => {'1' => f1_w_king, '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => f8_b_rook},
                'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => g7_w_promo_pawn, '8' => ' '},
                'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              })
              board_promotion.instance_variable_set(:@in_play, {
                'white' => [g7_w_promo_pawn, f1_w_king], 'black' => [b5_b_king, f8_b_rook]
              })
              board_promotion.instance_variable_set(:@king, {
                'black' => b5_b_king, 'white' => f1_w_king
              })
              allow(Rook).to receive(:new).with('f8', 'white').and_return(w_rook)
              allow(g7_w_promo_pawn).to receive(:find_move_type).with(promo_move[1], board_promotion).and_return(:promotion)
              allow(FilteredBoard).to receive(:new).with(board_promotion, promo_move[0], promo_move[1], :promotion).and_return(filtered_promo)
              allow(w_rook).to receive(:has_moved=).with(true)
              allow(f8_b_rook).to receive(:location=).with(nil)
              allow(g7_w_promo_pawn).to receive(:location=).with('f8')
            end
            it 'adds queen to in_play list and takes out pawn' do
              expect{board_promotion.execute_move(promo_move, player1)}.to change{board_promotion.in_play['white']}.from([g7_w_promo_pawn, f1_w_king]).to([f1_w_king, w_rook])
            end
            it 'puts queen in the sq on the board' do
              expect{board_promotion.execute_move(promo_move, player1)}.to change{board_promotion.sq(promo_move[1])}.from(f8_b_rook).to(w_rook)
            end
            it 'calls for the queen\'s has_moved status to be true' do
              expect(w_rook).to receive(:has_moved=).with(true)
              board_promotion.execute_move(promo_move, player1)
            end
            it 'takes promoted pawn off of board' do
              expect{board_promotion.execute_move(promo_move, player1)}.to change{board_promotion.sq(promo_move[0])}.from(g7_w_promo_pawn).to(' ')
            end
            it 'takes taken piece out of in_play' do
              expect{board_promotion.execute_move(promo_move, player1)}.to change{board_promotion.in_play['black']}.from([b5_b_king, f8_b_rook]).to([b5_b_king])
            end          
          end
        end
      end
    end
  end

  describe '#sq' do
    subject(:board_sq) {described_class.new}
    let(:pawn_c3) {instance_double(Pawn)}
    let(:queen_f2) {instance_double(Queen)}
    before do
      board_sq.instance_variable_set(:@squares, { 
        'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        'c' => {'1' => ' ', '2' => ' ', '3' => pawn_c3, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        'f' => {'1' => ' ', '2' => queen_f2, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
        })      
    end
    context 'when sq location contains instance of a pawn object' do
      it 'returns the pawn instance' do
        expect(board_sq.sq('c3')).to be pawn_c3
      end
    end
    context 'when sq location contains a space character' do
      it 'returns the space character' do
        expect(board_sq.sq('g6')).to be ' '
      end
    end
    context 'when sq location contains an instance of a queen object' do
      it 'returns the queen instance' do
        expect(board_sq.sq('f2')).to be queen_f2
      end
    end
    context 'when entered location is "false"' do
      it 'returns false' do
        expect(board_sq.sq(false)).to be false
      end
    end
  end
  describe '#in_check?' do
    subject(:board_check) {described_class.new}
    context 'when black is in check, but not white' do
      let(:a2_w_pawn) {instance_double(Pawn, color: 'white', location: 'a2', find_moves: ['a3'])}
      let(:b2_w_pawn) {instance_double(Pawn, color: 'white', location: 'b2', find_moves: ['b3'])}
      let(:c2_w_pawn) {instance_double(Pawn, color: 'white', location: 'c2', find_moves: ['c3'])}
      let(:d2_w_pawn) {instance_double(Pawn, color: 'white', location: 'd2', find_moves: ['d3'])}
      let(:e2_w_pawn) {instance_double(Pawn, color: 'white', location: 'e2', find_moves: ['e3'])}
      let(:f2_w_pawn) {instance_double(Pawn, color: 'white', location: 'f2', find_moves: ['f3'])}
      let(:g3_w_pawn) {instance_double(Pawn, color: 'white', location: 'g3', find_moves: ['g4'])}
      let(:h2_w_pawn) {instance_double(Pawn, color: 'white', location: 'h2', find_moves: ['h3'])}
      let(:a1_w_rook) {instance_double(Rook, color: 'white', location: 'a1', find_moves: [])}
      let(:b1_w_knight) {instance_double(Knight, color: 'white', location: 'b1', find_moves: ['a3', 'c3'])}
      let(:c1_w_bishop) {instance_double(Bishop, color: 'white', location: 'c1', find_moves: [])}
      let(:d1_w_queen) {instance_double(Queen, color: 'white', location: 'd1', find_moves: [])}
      let(:e1_w_king) {instance_double(King, color: 'white', location: 'e1', find_moves: ['f1'])}
      let(:g1_w_knight) {instance_double(Knight, color: 'white', location: 'g1', find_moves: ['f3', 'h3'])}
      let(:h1_w_rook) {instance_double(Rook, color: 'white', location: 'h1', find_moves: [])}
      let(:h5_w_bishop) {instance_double(Bishop, color: 'white', location: 'h5', find_moves: ['f3', 'g4', 'g6', 'f7', 'e8'])}

      let(:a5_b_pawn) {instance_double(Pawn, color: 'black', location: 'a5', find_moves: ['a4'])}
      let(:b7_b_pawn) {instance_double(Pawn, color: 'black', location: 'b7', find_moves: ['b6'])}
      let(:c7_b_pawn) {instance_double(Pawn, color: 'black', location: 'c7', find_moves: [])}
      let(:d7_b_pawn) {instance_double(Pawn, color: 'black', location: 'd7', find_moves: ['d6'])}
      let(:e5_b_pawn) {instance_double(Pawn, color: 'black', location: 'e5', find_moves: ['e4'])}
      let(:f6_b_pawn) {instance_double(Pawn, color: 'black', location: 'f6', find_moves: ['f5'])}
      let(:g7_b_pawn) {instance_double(Pawn, color: 'black', location: 'g7', find_moves: ['g6'])}
      let(:h7_b_pawn) {instance_double(Pawn, color: 'black', location: 'h7', find_moves: ['h6'])}
      let(:a8_b_rook) {instance_double(Rook, color: 'black', location: 'a1', find_moves: ['a7', 'a6'])}
      let(:c6_b_knight) {instance_double(Knight, color: 'black', location: 'c6', find_moves: ['b4', 'd4', 'e7', 'b8', 'a7'])}
      let(:c8_b_bishop) {instance_double(Bishop, color: 'black', location: 'c8', find_moves: [])}
      let(:d8_b_queen) {instance_double(Queen, color: 'black', location: 'd8', find_moves: ['e7'])}
      let(:e8_b_king) {instance_double(King, color: 'black', location: 'e8', find_moves: ['e7', 'f7'])}
      let(:g8_b_knight) {instance_double(Knight, color: 'black', location: 'g8', find_moves: ['e7', 'h6'])}
      let(:h8_b_rook) {instance_double(Rook, color: 'black', location: 'h8', find_moves: [])}
      let(:f8_b_bishop) {instance_double(Bishop, color: 'black', location: 'f8', find_moves: ['e7', 'd6', 'c5', 'b4', 'a3'])}
      before do
        board_check.instance_variable_set(:@squares, {
          'a' => {'1' => a1_w_rook, '2' => a2_w_pawn, '3' => ' ', '4' => ' ', '5' => a5_b_pawn, '6' => ' ', '7' => ' ', '8' => a8_b_rook},
          'b' => {'1' => b1_w_knight, '2' => b2_w_pawn, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => b7_b_pawn, '8' => ' '},
          'c' => {'1' => c1_w_bishop, '2' => c2_w_pawn, '3' => ' ', '4' => ' ', '5' => ' ', '6' => c6_b_knight, '7' => c7_b_pawn, '8' => c8_b_bishop},
          'd' => {'1' => d1_w_queen, '2' => d2_w_pawn, '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => d7_b_pawn, '8' => d8_b_queen},
          'e' => {'1' => e1_w_king, '2' => e2_w_pawn, '3' => ' ', '4' => ' ', '5' => e5_b_pawn, '6' => ' ', '7' => ' ', '8' => e8_b_king},
          'f' => {'1' => ' ', '2' => f2_w_pawn, '3' => ' ', '4' => ' ', '5' => ' ', '6' => f6_b_pawn, '7' => ' ', '8' => f8_b_bishop},
          'g' => {'1' => g1_w_knight, '2' => ' ', '3' => g3_w_pawn, '4' => ' ', '5' => ' ', '6' => ' ', '7' => g7_b_pawn, '8' => g8_b_knight},
          'h' => {'1' => h1_w_rook, '2' => h2_w_pawn, '3' => ' ', '4' => ' ', '5' => h5_w_bishop, '6' => ' ', '7' => h7_b_pawn, '8' => h8_b_rook},
          })

        board_check.instance_variable_set(:@in_play, {'black' => [
          a5_b_pawn, b7_b_pawn, c7_b_pawn, d7_b_pawn,
          e5_b_pawn, f6_b_pawn, g7_b_pawn, h7_b_pawn,
          a8_b_rook, c6_b_knight, c8_b_bishop, d8_b_queen,
          e8_b_king, g8_b_knight, h8_b_rook, f8_b_bishop],
          'white' => [
          a2_w_pawn, b2_w_pawn, c2_w_pawn, d2_w_pawn,
          e2_w_pawn, f2_w_pawn, g3_w_pawn, h2_w_pawn,
          a1_w_rook, b1_w_knight, c1_w_bishop, d1_w_queen,
          e1_w_king, g1_w_knight, h1_w_rook, h5_w_bishop]
        })

        # king locations do not need to be set since kings in this config have not moved
        # so the locations set as initialization will be accurate
      end
      context 'when checking if black is in check' do
        it 'returns true' do
          expect(board_check.in_check?('black')).to be true
        end
        it 'does not change the board' do
          expect {board_check.in_check?('black')}.not_to change {board_check.squares}
        end
        context 'when checking for after a theoretical black king move out of check' do
          let(:e7_b_king_theo) {instance_double(King, color: 'black', location: 'e7')}
          let(:e8e7_filtered_board) {instance_double(FilteredBoard, 
            in_play: {'white' => [
              a2_w_pawn, b2_w_pawn, c2_w_pawn, d2_w_pawn,
              e2_w_pawn, f2_w_pawn, g3_w_pawn, h2_w_pawn,
              a1_w_rook, b1_w_knight, c1_w_bishop, d1_w_queen,
              e1_w_king, g1_w_knight, h1_w_rook, h5_w_bishop]
            },
            king: {'black' => e7_b_king_theo, 'white' => e1_w_king}
          )}
          before do
            # This return is actually the same as the regular board since the bishop can move to 'e8' whether or not the king is there
            allow(h5_w_bishop).to receive(:find_moves).with(e8e7_filtered_board).and_return(['f3', 'g4', 'g6', 'f7', 'e8'])
          end
          it 'returns false' do
            expect(board_check.in_check?('black', e8e7_filtered_board)).to be false
          end
          it 'does not change the board' do
            expect {board_check.in_check?('black', e8e7_filtered_board)}.not_to change {board_check.squares}
          end          
        end
        context 'when checking for after a theoretical black king move that keeps black in check' do
          let(:f7_b_king_theo) {instance_double(King, color: 'black', location: 'f7')}
          let(:e8f7_filtered_board) {instance_double(FilteredBoard,
            in_play: {'white' => [
              a2_w_pawn, b2_w_pawn, c2_w_pawn, d2_w_pawn,
              e2_w_pawn, f2_w_pawn, g3_w_pawn, h2_w_pawn,
              a1_w_rook, b1_w_knight, c1_w_bishop, d1_w_queen,
              e1_w_king, g1_w_knight, h1_w_rook, h5_w_bishop
            ]},
            king: {'black' => f7_b_king_theo, 'white' => e1_w_king}
          )}
          before do
            allow(h5_w_bishop).to receive(:find_moves).with(e8f7_filtered_board).and_return(['f3', 'g4', 'g6', 'f7'])
          end
          it 'returns true' do
            expect(board_check.in_check?('black', e8f7_filtered_board)).to be true
          end
          it 'does not change the board' do
            expect {board_check.in_check?('black', e8f7_filtered_board)}.not_to change {board_check.squares}
          end
        end
        context 'when checking for a theoretical pawn block out of check' do
          let(:g7g6_filtered_board) {instance_double(FilteredBoard,
            in_play: {'white' => [
            a2_w_pawn, b2_w_pawn, c2_w_pawn, d2_w_pawn,
            e2_w_pawn, f2_w_pawn, g3_w_pawn, h2_w_pawn,
            a1_w_rook, b1_w_knight, c1_w_bishop, d1_w_queen,
            e1_w_king, g1_w_knight, h1_w_rook, h5_w_bishop
            ]},
            king: {'black' => e8_b_king, 'white' => e1_w_king}
          )}
          before do
            allow(h5_w_bishop).to receive(:find_moves).with(g7g6_filtered_board).and_return(['f3', 'g4', 'g6'])
          end
          it 'returns false' do
            expect(board_check.in_check?('black', g7g6_filtered_board)).to be false
          end
          it 'does not change the board' do
            expect {board_check.in_check?('black', g7g6_filtered_board)}.not_to change {board_check.squares}
          end
        end
        context 'when checking for a theoretical pawn move that keeps in chekc'
      end
      context 'when checking if white is in check' do
        it 'returns false' do
          expect(board_check.in_check?('white')).to be false
        end
        it 'does not change the board' do
          expect {board_check.in_check?('white')}.not_to change {board_check.squares}
        end
      end
    end
    context 'when white is in check, but not black' do
      let(:g6_b_queen) {instance_double(Queen, color: 'black', location: 'g6', find_moves: ['g1', 'g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'h6', 'f6', 'h5', 'h7', 'f7', 'e8'])}
      let(:e6_b_king) {instance_double(King, color: 'black', location: 'e6', find_moves: ['e5', 'd5', 'd6', 'd7', 'e7', 'f7', 'f6'])}
      let(:f5_b_rook) {instance_double(Rook, color: 'black', location: 'f5', find_moves: ['f3', 'f4', 'f6', 'f7', 'f8', 'a5', 'b5', 'c5', 'd5', 'e5', 'g5', 'h5'])}
      let(:c6_b_bishop) {instance_double(Bishop, color: 'black', location: 'c6', find_moves: ['a4', 'b5', 'd7', 'e8', 'd5', 'b7', 'a8'])}      

      let(:e4_w_pawn) {instance_double(Pawn, color: 'white', location: 'e4', find_moves: ['e5', 'f5'])}
      let(:f3_w_king) {instance_double(King, color: 'white', location: 'f3', find_moves: ['f4', 'g4', 'g3', 'g2', 'f2', 'e2'])}
      let(:a5_w_rook) {instance_double(Rook, color: 'white', location: 'a5', find_moves: ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a5', 'b5', 'c5', 'd5', 'e5', 'f5'])}
      before do
        board_check.instance_variable_set(:@squares, {
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => a5_w_rook, '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => c6_b_bishop, '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => e4_w_pawn, '5' => ' ', '6' => e6_b_king, '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => f3_w_king, '4' => ' ', '5' => f5_b_rook, '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => g6_b_queen, '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })

        board_check.instance_variable_set(:@in_play, { 
          'black' => [g6_b_queen, e6_b_king, f5_b_rook, c6_b_bishop],
          'white' => [e4_w_pawn, f3_w_king, a5_w_rook]
        })

        board_check.instance_variable_set(:@king, {'black' => e6_b_king, 'white' => f3_w_king})

      end
      context 'when checking white' do
        it 'returns true' do
          expect(board_check.in_check?('white')).to be true
        end
        it 'does not change the board' do
          expect { board_check.in_check?('white') }.not_to change { board_check.squares }
        end
        context 'when theoretical white taker rook moves white out of check' do
          let(:a5_f5_filtered_board) {instance_double(FilteredBoard, in_play: {'black' => [g6_b_queen, e6_b_king, c6_b_bishop]},
            king: {'black' => e6_b_king, 'white' => f3_w_king})}
          before do
            allow(e6_b_king).to receive(:find_moves).with(a5_f5_filtered_board).and_return(['e5', 'f5', 'd5', 'd6', 'd7', 'e7', 'f7', 'f6'])
            allow(g6_b_queen).to receive(:find_moves).with(a5_f5_filtered_board).and_return(['g1', 'g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'h6', 'f6', 'f5', 'h5', 'h7', 'f7', 'e8'])
          end
          it 'returns false' do
            expect(board_check.in_check?('white', a5_f5_filtered_board)).to be false
          end
          it 'does not change board' do
            expect {board_check.in_check?('white', a5_f5_filtered_board)}.not_to change {board_check.squares}
          end
        end
        context 'when theoretical white taker pawn moves and keeps in check' do
          let(:e4_f5_filtered_board) {instance_double(FilteredBoard, in_play: {'black' => [g6_b_queen, e6_b_king, c6_b_bishop]},
            king: {'black' => e6_b_king, 'white' => f3_w_king})}
          before do
            allow(e6_b_king).to receive(:find_moves).with(e4_f5_filtered_board).and_return(['e5', 'f5', 'd5', 'd6', 'd7', 'e7', 'f7', 'f6'])
            allow(g6_b_queen).to receive(:find_moves).with(e4_f5_filtered_board).and_return(['g1', 'g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'h6', 'f6', 'f5', 'h5', 'h7', 'f7', 'e8'])
            allow(c6_b_bishop).to receive(:find_moves).with(e4_f5_filtered_board).and_return(['a4', 'b5', 'd7', 'e8', 'f3', 'e4', 'd5', 'b7', 'a8'])
          end
          it 'returns true' do
            expect(board_check.in_check?('white', e4_f5_filtered_board)).to be true
          end
          it 'does not change the board' do
            expect {board_check.in_check?('white', e4_f5_filtered_board)}.not_to change {board_check.squares}
          end
        end
      end
      context 'when checking black' do
        it 'returns false' do
          expect(board_check.in_check?('black')).to be false
        end
        it 'does not change the board' do
          expect{board_check.in_check?('black')}.not_to change {board_check.squares}
        end           
      end
    end
    context 'when no one is in check' do
      let(:g6_b_queen) {instance_double(Queen, color: 'black', location: 'g6', find_moves: ['g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'h6', 'f6', 'h5', 'h7', 'f7'])}
      let(:e6_b_king) {instance_double(King, color: 'black', location: 'e6', find_moves: ['e5', 'd5', 'd6', 'd7', 'e7', 'f7', 'f6'])}
      let(:g5_b_rook) {instance_double(Rook, color: 'black', location: 'g5', find_moves: ['g1', 'g2', 'g3', 'g4', 'a5', 'b5', 'c5', 'd5', 'e5', 'g5', 'h5'])}
      let(:c6_b_bishop) {instance_double(Bishop, color: 'black', location: 'c6', find_moves: ['a4', 'b5', 'd7', 'e8', 'd5', 'b7', 'b8'])}      

      let(:e4_w_pawn) {instance_double(Pawn, color: 'white', location: 'e4', find_moves: ['e5', 'f5'])}
      let(:f3_w_king) {instance_double(King, color: 'white', location: 'f3', find_moves: ['f4', 'g4', 'g3', 'g2', 'f2', 'e2'])}
      let(:e3_w_rook) {instance_double(Rook, color: 'white', location: 'e3', find_moves: ['e1', 'e2', 'a3', 'b3', 'c3', 'd3'])}
      before do
        board_check.instance_variable_set(:@squares, {
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => c6_b_bishop, '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => e3_w_rook, '4' => e4_w_pawn, '5' => ' ', '6' => e6_b_king, '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => f3_w_king, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => g5_b_rook, '6' => g6_b_queen, '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })

        board_check.instance_variable_set(:@in_play, {
          'black' => [g6_b_queen, e6_b_king, g5_b_rook, c6_b_bishop], 
          'white' => [e4_w_pawn, f3_w_king, e3_w_rook
        ]})

        board_check.instance_variable_set(:@king, {'black' => e6_b_king, 'white' => f3_w_king})
      end
      context 'when checking for white' do
        it 'returns false' do
          expect(board_check.in_check?('white')).to be false
        end
        it 'does not change the board' do
          expect {board_check.in_check?('white')}.not_to change {board_check.squares}
        end
      end
      context 'when checking for black' do
        it 'returns false' do
          expect(board_check.in_check?('black')).to be false
        end
        it 'does not change the board' do
          expect {board_check.in_check?('black')}.not_to change {board_check.squares}
        end
      end      
    end
  end

  # These tests are not completely isolated. Private methods call an instance of FilteredBoard that is not mocked
  describe '#mate?' do
    subject(:board_mate) {described_class.new}
    context 'when black is in mate' do
      let(:d4_w_king) {instance_double(King, color: 'white', location: 'd4', find_moves: ['c5', 'e4', 'e3', 'd3', 'c3', 'c4'])}
      let(:e5_w_bishop) {instance_double(Bishop, color: 'white', location: 'e5', find_moves: ['b8', 'c7', 'd6', 'f4', 'g3', 'h2', 'f6', 'g7', 'h8'])}
      let(:d5_w_pawn) {instance_double(Pawn, color: 'white', location: 'd5', find_moves: ['d6', 'e6'])}
      let(:h6_w_rook) {instance_double(Rook, color: 'white', location: 'h6', find_moves: ['e6', 'f6', 'g6', 'h1', 'h2', 'h3', 'h4' 'h5', 'h7', 'h8'])}

      let(:h8_b_king) {instance_double(King, color: 'black', location: 'h8', find_moves: ['g7', 'h7'])}
      let(:g8_b_bishop) {instance_double(Bishop, color: 'black', location: 'g8', find_moves: ['f7', 'h7'])}
      let(:e6_b_queen) {instance_double(Queen, color: 'black', location: 'e6', find_moves: ['c8', 'd7', 'e7', 'e8', 'f7', 'a6', 'b6', 'c6', 'd6', 'f6', 'g6', 'h6', 'd5', 'e5', 'f5', 'g4', 'h3'])}
      let(:f3_b_rook) {instance_double(Rook, color: 'black', location: 'f3', find_moves: ['a3', 'b3', 'c3', 'd3', 'e3', 'g3', 'h3', 'f1', 'f2', 'f4', 'f5', 'f6', 'f7', 'f8'])}
      before do
        board_mate.instance_variable_set(:@squares, {
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => d4_w_king, '5' => d5_w_pawn, '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => e5_w_bishop, '6' => e6_b_queen, '7' => ' ', '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => f3_b_rook, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => g8_b_bishop},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => h6_w_rook, '7' => ' ', '8' => h8_b_king},
          })

        board_mate.instance_variable_set(:@in_play, {
          'black' => [h8_b_king, g8_b_bishop, e6_b_queen, f3_b_rook],
          'white' => [d4_w_king, e5_w_bishop, d5_w_pawn, h6_w_rook]
        })

        board_mate.instance_variable_set(:@king, {'black' => h8_b_king, 'white' => d4_w_king})

        allow(d4_w_king).to receive(:find_move_type).and_return(:standard) 
        allow(e5_w_bishop).to receive(:find_move_type).and_return(:standard)
        allow(d5_w_pawn).to receive(:find_move_type).and_return(:standard)
        allow(h6_w_rook).to receive(:find_move_type).and_return(:standard)

        allow(h8_b_king).to receive(:find_move_type).and_return(:standard) 
        allow(g8_b_bishop).to receive(:find_move_type).and_return(:standard)
        allow(e6_b_queen).to receive(:find_move_type).and_return(:standard)
        allow(f3_b_rook).to receive(:find_move_type).and_return(:standard)
      end
      context 'when calling with "black"' do
        it 'returns true' do
          expect(board_mate.mate?('black')).to be true
        end
      end
      context 'when calling with "white"' do
        it 'returns false' do
          expect(board_mate.mate?('white')).to be false
        end
      end
    end
    context 'when white is in mate' do
      let(:d4_w_king) {instance_double(King, color: 'white', location: 'd4', find_moves: ['c5', 'e5', 'e4', 'e3', 'd3', 'c3'], class: King)}
      let(:c4_w_bishop) {instance_double(Bishop, color: 'white', location: 'c4', find_moves: ['a6', 'b5', 'd3', 'e2', 'f1', 'b3', 'a2'])}
      let(:d5_w_pawn) {instance_double(Pawn, color: 'white', location: 'd5', find_moves: ['d6', 'e6'])}
      let(:h4_w_rook) {instance_double(Rook, color: 'white', location: 'h4', find_moves: ['e4', 'f4', 'g4', 'h1', 'h2', 'h3', 'h5', 'h6', 'h7', 'h8'])}

      let(:e7_b_king) {instance_double(King, color: 'black', location: 'e7', find_moves: ['d6', 'd7', 'd8', 'e8', 'f8', 'f7', 'f6'], class: King)}
      let(:a7_b_bishop) {instance_double(Bishop, color: 'black', location: 'a7', find_moves: ['b8', 'b6', 'c5', 'd4'])}
      let(:e6_b_queen) {instance_double(Queen, color: 'black', location: 'e6', find_moves: ['c8', 'd7', 'f7', 'g8', 'a6', 'b6', 'c6', 'd6', 'f6', 'g6', 'h6', 'd5', 'e1', 'e2', 'e3', 'e4', 'e5', 'f5', 'g4', 'h3'])}
      let(:f3_b_rook) {instance_double(Rook, color: 'black', location: 'f3', find_moves: ['a3', 'b3', 'c3', 'd3', 'e3', 'g3', 'h3', 'f1', 'f2', 'f4', 'f5', 'f6', 'f7', 'f8'])}
      before do
        board_mate.instance_variable_set(:@squares, {
          'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => a7_b_bishop, '8' => ' '},
          'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => c4_w_bishop, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => d4_w_king, '5' => d5_w_pawn, '6' => ' ', '7' => ' ', '8' => ' '},
          'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => e6_b_queen, '7' => e7_b_king, '8' => ' '},
          'f' => {'1' => ' ', '2' => ' ', '3' => f3_b_rook, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => h4_w_rook, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
          })

        board_mate.instance_variable_set(:@in_play, {
          'black' => [e7_b_king, a7_b_bishop, e6_b_queen, f3_b_rook],
          'white' => [d4_w_king, c4_w_bishop, d5_w_pawn, h4_w_rook]
        })

        board_mate.instance_variable_set(:@king, {'black' => e7_b_king, 'white' => d4_w_king})

        allow(d4_w_king).to receive(:find_move_type).and_return(:standard) 
        allow(c4_w_bishop).to receive(:find_move_type).and_return(:standard)
        allow(d5_w_pawn).to receive(:find_move_type).and_return(:standard)
        allow(h4_w_rook).to receive(:find_move_type).and_return(:standard)

        allow(e7_b_king).to receive(:find_move_type).and_return(:standard) 
        allow(a7_b_bishop).to receive(:find_move_type).and_return(:standard)
        allow(e6_b_queen).to receive(:find_move_type).and_return(:standard)
        allow(f3_b_rook).to receive(:find_move_type).and_return(:standard)
      end
      context 'when calling with "white"' do
        it 'returns true' do
          expect(board_mate.mate?('white')).to be true
        end
      end
      context 'when calling with "black"' do
        it 'returns false' do
          expect(board_mate.mate?('black')).to be false
        end        
      end

    end

    context 'when no one is in mate' do
      context 'when white is in check but not mate' do
        context 'can get out of check by blocking' do
          let(:d4_w_king) {instance_double(King, color: 'white', location: 'd4', find_moves: ['c5', 'e5', 'e4', 'e3', 'd3', 'c3'], class: King)}
          let(:a5_w_bishop) {instance_double(Bishop, color: 'white', location: 'a5', find_moves: ['b4', 'c3', 'd2', 'e1', 'b6', 'c7', 'd8'])}
          let(:d5_w_pawn) {instance_double(Pawn, color: 'white', location: 'd5', find_moves: ['d6', 'e6'])}
          let(:h4_w_rook) {instance_double(Rook, color: 'white', location: 'h4', find_moves: ['e4', 'f4', 'g4', 'h1', 'h2', 'h3', 'h5', 'h6', 'h7', 'h8'])}
    
          let(:e7_b_king) {instance_double(King, color: 'black', location: 'e7', find_moves: ['d6', 'd7', 'd8', 'e8', 'f8', 'f7', 'f6'], class: King)}
          let(:a7_b_bishop) {instance_double(Bishop, color: 'black', location: 'a7', find_moves: ['b8', 'b6', 'c5', 'c4'])}
          let(:e6_b_queen) {instance_double(Queen, color: 'black', location: 'e6', find_moves: ['c8', 'd7', 'f7', 'g8', 'a6', 'b6', 'c6', 'd6', 'f6', 'g6', 'h6', 'd5', 'e1', 'e2', 'e3', 'e4', 'e5', 'f5', 'g4', 'h3'])}
          let(:f3_b_rook) {instance_double(Rook, color: 'black', location: 'f3', find_moves: ['a3', 'b3', 'c3', 'd3', 'e3', 'g3', 'h3', 'f1', 'f2', 'f4', 'f5', 'f6', 'f7', 'f8'])}
          before do
            board_mate.instance_variable_set(:@squares, {
              'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => a5_w_bishop, '6' => ' ', '7' => a7_b_bishop, '8' => ' '},
              'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => d4_w_king, '5' => d5_w_pawn, '6' => ' ', '7' => ' ', '8' => ' '},
              'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => e6_b_queen, '7' => e7_b_king, '8' => ' '},
              'f' => {'1' => ' ', '2' => ' ', '3' => f3_b_rook, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => h4_w_rook, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            })
    
            board_mate.instance_variable_set(:@in_play, {
              'black' => [e7_b_king, a7_b_bishop, e6_b_queen, f3_b_rook],
              'white' => [d4_w_king, a5_w_bishop, d5_w_pawn, h4_w_rook]
            })
    
            board_mate.instance_variable_set(:@king, {'black' => e7_b_king, 'white' => d4_w_king})
            allow(d4_w_king).to receive(:find_move_type).and_return(:standard) 
            allow(a5_w_bishop).to receive(:find_move_type).and_return(:standard)
            allow(d5_w_pawn).to receive(:find_move_type).and_return(:standard)
            allow(h4_w_rook).to receive(:find_move_type).and_return(:standard)
          end
          context 'when calling with "white"' do
            it 'returns false' do
              expect(board_mate.mate?('white')).to be false
            end            
          end
        end
      
      end
      context 'when a black is in stalemate (for our purposes a type of mate)' do
        subject(:board_stalemate) {described_class.new}
        let(:h8_b_king) {instance_double(King, location: 'h8', color: 'black', class: King, find_moves:['g8', 'g7', 'h7'])}
        let(:h6_w_king) {instance_double(King, location: 'h6', color: 'white', class: King, find_moves:['g7', 'h7', 'g5', 'h5'])}
        let(:g6_w_king) {instance_double(King, location: 'g6', color: 'white', find_moves:['g1', 'g2', 'g3', 'g4', 'g5', 'g7', 'g8', 'a6', 'b6', 'c6', 'd6', 'e6', 'f6'])}
        before do
          board_stalemate.instance_variable_set(:@squares, {
            'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => g6_w_king, '7' => ' ', '8' => ' '},
            'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => h6_w_king, '7' => ' ', '8' => h8_b_king},
          })
  
          board_stalemate.instance_variable_set(:@in_play, {
            'black' => [h8_b_king],
            'white' => [h6_w_king, g6_w_king]
          })
  
          board_stalemate.instance_variable_set(:@king, {'black' => h8_b_king, 'white' => h6_w_king})
          allow(h8_b_king).to receive(:find_move_type).and_return(:standard)
          allow(h6_w_king).to receive(:find_move_type).and_return(:standard) 
          allow(g6_w_king).to receive(:find_move_type).and_return(:standard) 
        end
        it 'returns false' do
          expect(board_stalemate.mate?('black')).to be true
        end
      end
      context 'when black is in check but not mate' do
        context 'can get out of check by moving king' do
          let(:d4_w_king) {instance_double(King, color: 'white', location: 'd4', find_moves: ['c5', 'e5', 'e4', 'e3', 'd3', 'c3'], class: King)}
          let(:b4_w_bishop) {instance_double(Bishop, color: 'white', location: 'b4', find_moves: ['a5', 'a3', 'c5', 'd6', 'e7', 'c3', 'd2', 'e1'])}
          let(:d5_w_pawn) {instance_double(Pawn, color: 'white', location: 'd5', find_moves: ['d6', 'e6'])}
          let(:h4_w_rook) {instance_double(Rook, color: 'white', location: 'h4', find_moves: ['e4', 'f4', 'g4', 'h1', 'h2', 'h3', 'h5', 'h6', 'h7', 'h8'])}
    
          let(:e7_b_king) {instance_double(King, color: 'black', location: 'e7', find_moves: ['d6', 'd7', 'd8', 'e8', 'f8', 'f7', 'f6'], class: King)}
          let(:a8_b_bishop) {instance_double(Bishop, color: 'black', location: 'a8', find_moves: ['b7', 'c6', 'd5'])}
          let(:e6_b_queen) {instance_double(Queen, color: 'black', location: 'e6', find_moves: ['c8', 'd7', 'f7', 'g8', 'a6', 'b6', 'c6', 'd6', 'f6', 'g6', 'h6', 'd5', 'e1', 'e2', 'e3', 'e4', 'e5', 'f5', 'g4', 'h3'])}
          let(:f3_b_rook) {instance_double(Rook, color: 'black', location: 'f3', find_moves: ['a3', 'b3', 'c3', 'd3', 'e3', 'g3', 'h3', 'f1', 'f2', 'f4', 'f5', 'f6', 'f7', 'f8'])}
          before do
            board_mate.instance_variable_set(:@squares, {
              'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => a8_b_bishop},
              'b' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => b4_w_bishop, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => d4_w_king, '5' => d5_w_pawn, '6' => ' ', '7' => ' ', '8' => ' '},
              'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => e6_b_queen, '7' => e7_b_king, '8' => ' '},
              'f' => {'1' => ' ', '2' => ' ', '3' => f3_b_rook, '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => h4_w_rook, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            })
    
            board_mate.instance_variable_set(:@in_play, {
              'black' => [e7_b_king, a8_b_bishop, e6_b_queen, f3_b_rook],
              'white' => [d4_w_king, b4_w_bishop, d5_w_pawn, h4_w_rook]
            })
  
            board_mate.instance_variable_set(:@king, {'black' => e7_b_king, 'white' => d4_w_king})

            allow(d4_w_king).to receive(:find_move_type).and_return(:standard) 
            allow(b4_w_bishop).to receive(:find_move_type).and_return(:standard)
            allow(d5_w_pawn).to receive(:find_move_type).and_return(:standard)
            allow(h4_w_rook).to receive(:find_move_type).and_return(:standard)

            allow(e7_b_king).to receive(:find_move_type).and_return(:standard) 
            allow(a8_b_bishop).to receive(:find_move_type).and_return(:standard)
            allow(e6_b_queen).to receive(:find_move_type).and_return(:standard)
            allow(f3_b_rook).to receive(:find_move_type).and_return(:standard)
          end  
          context 'when calling with "black"' do
            it 'returns false' do
              expect(board_mate.mate?('black')).to be false
            end              
          end
        end
        context 'can get out of check by taking threat' do
          let(:d4_w_king) {instance_double(King, color: 'white', location: 'd4', find_moves: ['c5', 'e5', 'e4', 'e3', 'd3', 'c3'], class: King)}
          let(:b4_w_bishop) {instance_double(Bishop, color: 'white', location: 'b4', find_moves: ['a5', 'a3', 'c5', 'd6', 'e7', 'c3', 'd2', 'e1'])}
          let(:d5_w_pawn) {instance_double(Pawn, color: 'white', location: 'd5', find_moves: ['d6', 'e6'])}
          let(:h4_w_rook) {instance_double(Rook, color: 'white', location: 'h4', find_moves: ['e4', 'f4', 'g4', 'h1', 'h2', 'h3', 'h5', 'h6', 'h7', 'h8'])}
    
          let(:e7_b_king) {instance_double(King, color: 'black', location: 'e7', find_moves: ['d6', 'd7', 'd8', 'e8', 'f8', 'f7', 'f6'], class: King)}
          let(:a8_b_bishop) {instance_double(Bishop, color: 'black', location: 'a8', find_moves: ['b7', 'c6', 'd5'])}
          let(:e6_b_queen) {instance_double(Queen, color: 'black', location: 'e6', find_moves: ['c8', 'd7', 'f7', 'g8', 'a6', 'b6', 'c6', 'd6', 'f6', 'g6', 'h6', 'd5', 'e1', 'e2', 'e3', 'e4', 'e5', 'f5', 'g4', 'h3'])}
          let(:b3_b_rook) {instance_double(Rook, color: 'black', location: 'b3', find_moves: ['a3', 'f3', 'c3', 'd3', 'e3', 'g3', 'h3', 'b1', 'b2', 'b4'])}
          before do
            board_mate.instance_variable_set(:@squares, {
              'a' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => a8_b_bishop},
              'b' => {'1' => ' ', '2' => ' ', '3' => b3_b_rook, '4' => b4_w_bishop, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'c' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'd' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => d4_w_king, '5' => d5_w_pawn, '6' => ' ', '7' => ' ', '8' => ' '},
              'e' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => e6_b_queen, '7' => e7_b_king, '8' => ' '},
              'f' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'g' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => ' ', '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
              'h' => {'1' => ' ', '2' => ' ', '3' => ' ', '4' => h4_w_rook, '5' => ' ', '6' => ' ', '7' => ' ', '8' => ' '},
            })
    
            board_mate.instance_variable_set(:@in_play, {
              'black' => [e7_b_king, a8_b_bishop, e6_b_queen, b3_b_rook],
              'white' => [d4_w_king, b4_w_bishop, d5_w_pawn, h4_w_rook]
            })
  
            board_mate.instance_variable_set(:@king, {'black' => e7_b_king, 'white' => d4_w_king})

            allow(e7_b_king).to receive(:find_move_type).and_return(:standard) 
            allow(a8_b_bishop).to receive(:find_move_type).and_return(:standard)
            allow(e6_b_queen).to receive(:find_move_type).and_return(:standard)
            allow(b3_b_rook).to receive(:find_move_type).and_return(:standard)
          end
          context 'when calling "black"' do
            it 'returns false' do
              expect(board_mate.mate?('black')).to be false
            end                
          end
        end         
      end
    end
  end
end