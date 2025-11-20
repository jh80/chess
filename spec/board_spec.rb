# frozen_string_literal: true

require_relative '../lib/board'
describe Board do
  describe '#get_move' do
    subject(:board_move) { described_class.new }
    before do
      allow(board_move).to receive(:puts).with('What move do you want to make?
      Enter the coordinates of the piece you want to move and the square you want to move it to in the: a2, a4 format.')
    end
    context 'when the entered move is on board' do
      it 'returns a move array' do
        allow(board_move).to receive(:gets).and_return('a2 a4')
        expect(board_move.get_move).to eql(['a2', 'a4'])
      end
    end
    context 'when the entered move is off format from extra spaces (before, inbetween, and after)' do
      it 'returns a properly formated move array' do
        allow(board_move).to receive(:gets).and_return(' b4  b7   ')
        expect(board_move.get_move).to eql(['b4','b7'])
      end
      it 'returns an array with length 2' do
        allow(board_move).to receive(:gets).and_return(' b4  b7   ')
        expect(board_move.get_move.length).to eql(2)
      end
    end
    context 'when the move is incomplete and improperly formated with no spaces' do
      it 'returns an array with a length of 1' do
        allow(board_move).to receive(:gets).and_return('a4')
        expect(board_move.get_move.length).to eql(1)
      end
    end
    context 'when the move is three groups of characters divided by spaces' do
      it 'returns an array with a length of 3' do
        allow(board_move).to receive(:gets).and_return('df s9 l')
        expect(board_move.get_move.length).to eql(3)
      end
    end
  end
end