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
    
  end
end