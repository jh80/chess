# frozen_string_literal: true

require_relative '../lib/board'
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
      let(:pawn_a) {instance_double(Pawn, icon: '♙', location: 'a2', color: 'white')}
      let(:pawn_g) {instance_double(Pawn, icon: '♙', location: 'g2', color: 'white')}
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
        allow(pawn_a).to receive(:location=)
        allow(pawn_g).to receive(:location=)
        allow(pawn_a).to receive(:legal_move?).and_return(true)
        allow(pawn_g).to receive(:legal_move?).and_return(true)
      end

      context 'when coordinates are lowercase' do
        let(:move) {['a2', 'a4']}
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
          allow(pawn_f).to receive(:location=)
          allow(pawn_g).to receive(:location=)
          allow(pawn_g).to receive(:legal_move?).and_return(true)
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
        
        it 'takes piece out of correct color in_play_[color] variable' do
          expect(board_exec_take).to receive(:untrack_out_of_play).with(pawn_f)
          board_exec_take.execute_move(move, player)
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
      context 'when player is white, and piece is starting sq knight' do
        let(:player_av_move) {instance_double(Player, color: 'white')}
        it 'returns 0' do
          available_move = ['g1', 'h3']
          expect(board_available_move.execute_move(available_move, player_av_move)).to eql(0)
        end        
      end
      context 'when player is black and piece is starting sq pawn' do
        let(:player_av_move) {instance_double(Player, color: 'black')}
        it 'returns 0' do
          available_move = ['b7', 'b5']
          expect(board_available_move.execute_move(available_move, player_av_move)).to eql(0)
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
  end
end