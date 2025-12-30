# frozen_string_literal: true

require_relative '../lib/player.rb'
require_relative '../lib/board.rb'
describe Player do
  describe '#take_turn' do
    subject(:player_turn) { described_class.new('Black', 'black') }
    let(:board_turn) { instance_double(Board)}
    before do
      allow(board_turn).to receive(:in_check?).and_return(false)
    end
    context 'when the move entered is executable the first time' do
      before do
        allow(board_turn).to receive(:execute_move).and_return(0)
        allow(board_turn).to receive(:get_move)        
      end
      it 'sends #get_move to board one time' do
        expect(board_turn).to receive(:get_move).once
        player_turn.take_turn(board_turn)
      end

      it 'sends #execute_move to board one time' do
        expect(board_turn).to receive(:execute_move).once
        player_turn.take_turn(board_turn)
      end
    end
    context 'when the move entered is unexecutable, unexecutable, unexecutable then executable' do
      before do
        allow(board_turn).to receive(:execute_move).and_return(1, 4, 3, 0)
        allow(board_turn).to receive(:get_move)        
      end
      it 'sends #get_move to board four times' do
        expect(board_turn).to receive(:get_move).exactly(4).times
        player_turn.take_turn(board_turn)        
      end
      it 'sends #execute_move to board four times' do
        expect(board_turn).to receive(:execute_move).exactly(4).times
        player_turn.take_turn(board_turn)
      end
    end
    context 'when move entered last move was a dbl move from the opponent' do
      subject(:player2) {described_class.new('Black', 'black')}
      let(:board_enp_clear) {instance_double(Board)}
      before do
        allow(board_enp_clear).to receive(:get_move).with(player2).and_return(['d7', 'd6'])
        allow(board_enp_clear).to receive(:execute_move).and_return(0)
        allow(board_enp_clear).to receive(:in_check?).with('black').and_return(false)        
      end
      context 'when there is one enp pawn' do
        let(:f4_b_pawn) {instance_double(Pawn, color: 'black', location: 'f4', enp: {move_to: 'g3', take: 'g4'})}
        before do
          allow(f4_b_pawn).to receive(:enp=).with(nil)
          player2.instance_variable_set(:@enp_pawns, [f4_b_pawn])
        end
        it 'clears the players enp pawn list' do
          expect{player2.take_turn(board_enp_clear)}.to change{player2.instance_variable_get(:@enp_pawns)}.from([f4_b_pawn]).to([])
        end
        it 'clears the pawns enp status to nil' do
          expect(f4_b_pawn).to receive(:enp=).with(nil)
          player2.take_turn(board_enp_clear)
        end
      end
      context 'when there are two enp pawns' do
        let(:f4_b_pawn) {instance_double(Pawn, color: 'black', location: 'f4', enp: {move_to: 'g3', take: 'g4'})}
        let(:h4_b_pawn) {instance_double(Pawn, color: 'black', location: 'h4', enp: {move_to: 'g3', take: 'g4'})}
        before do
          allow(f4_b_pawn).to receive(:enp=).with(nil)
          allow(h4_b_pawn).to receive(:enp=).with(nil)
          player2.instance_variable_set(:@enp_pawns, [f4_b_pawn, h4_b_pawn])
        end
        it 'clears the player\'s enp pawn list' do
          expect{player2.take_turn(board_enp_clear)}.to change{player2.instance_variable_get(:@enp_pawns)}.from([f4_b_pawn, h4_b_pawn]).to([])
        end
      end
    end
  end
end