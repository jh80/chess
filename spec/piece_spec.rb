# frozen_string_literal: true

require_relative '../lib/piece'

describe Piece do
  
   # PRIVATE METHOD TESTS
   # describe '#up' do
  #   context 'when piece is white' do
  #     let(:piece_white) {described_class.new('a1', 'white')}
  #     context 'when entered location is a1 and shift is 4' do
  #       it 'returns a5' do
  #         expect(piece_white.up('a1', 4)).to eql('a5')
  #       end
  #     end
  #     context 'when entered location is b2 and shift is 2' do
  #       it 'returns b4' do
  #         expect(piece_white.up('b2', 2)).to eql('b4')
  #       end
  #     end
  #     context 'when entered location is c5 and shift is 2' do
  #       it 'returns c7' do
  #         expect(piece_white.up('c5', 2)).to eql('c7')
  #       end
  #     end
  #     context 'when entered location is c8 and shift is 1' do
  #       it 'returns false' do
  #         expect(piece_white.up('c8', 1)).to eql(false)
  #       end
  #     end
  #     context 'when a location not of the board is entered' do
  #       it 'returns false' do
  #         expect(piece_white.up('kjln', 9)).to eql (false)
  #       end
  #     end
  #   end
  #   context 'when piece is black' do
  #     let(:piece_black) {described_class.new('a1', 'black')}
  #     context 'when entered location is a1 and shift is 4' do
  #       it 'returns false' do
  #         expect(piece_black.up('a1', 4)).to eql(false)
  #       end
  #     end
  #     context 'when entered location is b3 and shift is 2' do
  #       it 'returns b1' do
  #         expect(piece_black.up('b3', 2)).to eql('b1')
  #       end
  #     end
  #     context 'when entered location is c5 and shift is 2' do
  #       it 'returns c3' do
  #         expect(piece_black.up('c5', 2)).to eql('c3')
  #       end
  #     end
  #     context 'when entered location is c8 and shift is 1' do
  #       it 'returns c7' do
  #         expect(piece_black.up('c8', 1)).to eql('c7')
  #       end
  #     end
  #     context 'when a location not of the board is entered' do
  #       it 'returns false' do
  #         expect(piece_black.up('kjln', 9)).to eql (false)
  #       end
  #     end
  #   end
  # end
  # describe '#down' do
  #   context 'when piece is white' do
  #     let(:piece_white) {described_class.new('a1', 'white')}
  #     context 'when entered location is a1 and shift is 4' do
  #       it 'returns false' do
  #         expect(piece_white.down('a1', 4)).to eql(false)
  #       end
  #     end
  #     context 'when entered location is b3 and shift is 2' do
  #       it 'returns b1' do
  #         expect(piece_white.down('b3', 2)).to eql('b1')
  #       end
  #     end
  #     context 'when entered location is c5 and shift is 2' do
  #       it 'returns c3' do
  #         expect(piece_white.down('c5', 2)).to eql('c3')
  #       end
  #     end
  #     context 'when entered location is c8 and shift is 1' do
  #       it 'returns c7' do
  #         expect(piece_white.down('c8', 1)).to eql('c7')
  #       end
  #     end
  #     context 'when a location not of the board is entered' do
  #       it 'returns false' do
  #         expect(piece_white.down('kjln', 9)).to eql (false)
  #       end
  #     end
  #   end
  #   context 'when piece is black' do
  #     let(:piece_black) {described_class.new('a1', 'black')}
  #     context 'when entered location is a1 and shift is 4' do
  #       it 'returns a5' do
  #         expect(piece_black.down('a1', 4)).to eql('a5')
  #       end
  #     end
  #     context 'when entered location is b3 and shift is 2' do
  #       it 'returns b5' do
  #         expect(piece_black.down('b3', 2)).to eql('b5')
  #       end
  #     end
  #     context 'when entered location is c5 and shift is 2' do
  #       it 'returns c7' do
  #         expect(piece_black.down('c5', 2)).to eql('c7')
  #       end
  #     end
  #     context 'when entered location is c8 and shift is 1' do
  #       it 'returns false' do
  #         expect(piece_black.down('c8', 1)).to eql(false)
  #       end
  #     end
  #     context 'when a location not of the board is entered' do
  #       it 'returns false' do
  #         expect(piece_black.down('kjln', 9)).to eql (false)
  #       end
  #     end
  #   end  
  # end
  # describe '#left' do
  #   context 'when piece is white' do
  #     let(:piece_white) {described_class.new('a1', 'white')}
  #     context 'when entered location is a1 and shift is 4' do
  #       it 'returns false' do
  #         expect(piece_white.left('a1', 4)).to eql(false)
  #       end
  #     end
  #     context 'when entered location is c2 and shift is 2' do
  #       it 'returns a2' do
  #         expect(piece_white.left('c2', 2)).to eql('a2')
  #       end
  #     end
  #     context 'when entered location is h5 and shift is 2' do
  #       it 'returns f5' do
  #         expect(piece_white.left('h5', 2)).to eql('f5')
  #       end
  #     end
  #     context 'when entered location is c8 and shift is 1' do
  #       it 'returns b8' do
  #         expect(piece_white.left('c8', 1)).to eql('b8')
  #       end
  #     end
  #     context 'when a location not of the board is entered' do
  #       it 'returns false' do
  #         expect(piece_white.left('kjln', 9)).to eql (false)
  #       end
  #     end
  #   end
  #   context 'when piece is black' do
  #     let(:piece_black) {described_class.new('a1', 'black')}
  #     context 'when entered location is a1 and shift is 4' do
  #       it 'returns e1' do
  #         expect(piece_black.left('a1', 4)).to eql('e1')
  #       end
  #     end
  #     context 'when entered location is b3 and shift is 2' do
  #       it 'returns d3' do
  #         expect(piece_black.left('b3', 2)).to eql('d3')
  #       end
  #     end
  #     context 'when entered location is c5 and shift is 2' do
  #       it 'returns e5' do
  #         expect(piece_black.left('c5', 2)).to eql('e5')
  #       end
  #     end
  #     context 'when entered location is f8 and shift is 3' do
  #       it 'returns false' do
  #         expect(piece_black.left('f8', 3)).to eql(false)
  #       end
  #     end
  #     context 'when a location not of the board is entered' do
  #       it 'returns false' do
  #         expect(piece_black.left('kjln', 9)).to eql (false)
  #       end
  #     end
  #   end
  # end
 
  # describe '#north' do
  #   context 'when piece is white' do
  #     let(:piece_white) {described_class.new('a1', 'white')}
  #     context 'when entered location is a1 and shift is 4' do
  #       it 'returns a5' do
  #         expect(piece_white.north('a1', 4)).to eql('a5')
  #       end
  #     end
  #     context 'when entered location is b2 and shift is 2' do
  #       it 'returns b4' do
  #         expect(piece_white.north('b2', 2)).to eql('b4')
  #       end
  #     end
  #     context 'when entered location is c5 and shift is 2' do
  #       it 'returns c7' do
  #         expect(piece_white.north('c5', 2)).to eql('c7')
  #       end
  #     end
  #     context 'when entered location is c8 and shift is 1' do
  #       it 'returns false' do
  #         expect(piece_white.north('c8', 1)).to eql(false)
  #       end
  #     end
  #   end
  #   context 'when piece is black' do
  #     let(:piece_black) {described_class.new('a1', 'black')}
  #     context 'when entered location is a1 and shift is 4' do
  #       it 'returns a5' do
  #         expect(piece_black.north('a1', 4)).to eql('a5')
  #       end
  #     end
  #     context 'when entered location is b2 and shift is 2' do
  #       it 'returns b4' do
  #         expect(piece_black.north('b2', 2)).to eql('b4')
  #       end
  #     end
  #     context 'when entered location is c5 and shift is 2' do
  #       it 'returns c7' do
  #         expect(piece_black.north('c5', 2)).to eql('c7')
  #       end
  #     end
  #     context 'when entered location is c8 and shift is 1' do
  #       it 'returns false' do
  #         expect(piece_black.north('c8', 1)).to eql(false)
  #       end
  #     end
  #     context 'when a location not of the board is entered' do
  #       it 'returns false' do
  #         expect(piece_black.north('kjln', 9)).to eql (false)
  #       end
  #     end
  #   end
  # end
  # describe '#south' do
  #   let(:piece_white) {described_class.new('a1', 'white')}
  #   context 'when entered location is a1 and shift is 4' do
  #     it 'returns false' do
  #       expect(piece_white.south('a1', 4)).to eql(false)
  #     end
  #   end
  #   context 'when entered location is b2 and shift is 1' do
  #     it 'returns b1' do
  #       expect(piece_white.south('b2', 1)).to eql('b1')
  #     end
  #   end
  #   context 'when entered location is c5 and shift is 2' do
  #     it 'returns c3' do
  #       expect(piece_white.south('c5', 2)).to eql('c3')
  #     end
  #   end
  #   context 'when entered location is c8 and shift is 1' do
  #     it 'returns c7' do
  #       expect(piece_white.south('c8', 1)).to eql('c7')
  #     end
  #   end
  # end
  # describe '#west' do
  #   let(:piece_black) {described_class.new('a1', 'black')}
  #   context 'when entered location is a1 and shift is 4' do
  #     it 'returns false' do
  #       expect(piece_black.west('a1', 4)).to eql(false)
  #     end
  #   end
  #   context 'when entered location is b2 and shift is 1' do
  #     it 'returns a2' do
  #       expect(piece_black.west('b2', 1)).to eql('a2')
  #     end
  #   end
  #   context 'when entered location is c5 and shift is 2' do
  #     it 'returns a5' do
  #       expect(piece_black.west('c5', 2)).to eql('a5')
  #     end
  #   end
  #   context 'when entered location is c8 and shift is 1' do
  #     it 'returns b8' do
  #       expect(piece_black.west('c8', 1)).to eql('b8')
  #     end
  #   end
  #   context 'when a location not of the board is entered' do
  #     it 'returns false' do
  #       expect(piece_black.west('kjln', 9)).to eql (false)
  #     end
  #   end   
  # end
  # describe '#east' do
  #   let(:piece_black) {described_class.new('a1', 'black')}
  #   context 'when entered location is a1 and shift is 4' do
  #     it 'returns e1' do
  #       expect(piece_black.east('a1', 4)).to eql('e1')
  #     end
  #   end
  #   context 'when entered location is b2 and shift is 1' do
  #     it 'returns c2' do
  #       expect(piece_black.east('b2', 1)).to eql('c2')
  #     end
  #   end
  #   context 'when entered location is c5 and shift is 3' do
  #     it 'returns f5' do
  #       expect(piece_black.east('c5', 3)).to eql('f5')
  #     end
  #   end
  #   context 'when entered location is h7 and shift is 1' do
  #     it 'returns false' do
  #       expect(piece_black.east('h7', 1)).to eql(false)
  #     end
  #   end
  #   context 'when a location not of the board is entered' do
  #     it 'returns false' do
  #       expect(piece_black.east('kjln', 9)).to eql (false)
  #     end
  #   end   
  # end
end