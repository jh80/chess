# frozen_string_literal: true

class Piece
  attr_reader :icon
  attr_accessor :location, :has_moved
  def initialize (location, color)
    @location = location
    @color = color
    @icon = nil
    @has_moved = false
  end

  def to_s
    self.icon
  end

  def find_move_type(move_to, board)
    moves = find_moves(board)
    return :standard if moves.include?(move_to)
    false
  end

  def location=(new_coords)
    @has_moved = true unless @has_moved
    @location = new_coords
  end

  private  

  def on_board?(location)
    /^[a-h][1-8]$/i.match?(location)
  end

# Determine what color/ if open of a sq
  def my_opponent?(sq_contents)
    return false if open?(sq_contents)
    return false if sq_contents.color == self.color
    return true
  end

  def my_color?(sq_contents)
    return false if open?(sq_contents)
    return true if sq_contents.color == self.color
    return false
  end

  def open?(sq_contents)
    return true if sq_contents == ' '
    false
  end

  # Does not distinguish between opponent sq and open sq
  def available_to_me?(board, sq_coords)
    return false unless sq_coords
    sq_contents = board.sq(sq_coords)
    return false if my_color?(sq_contents)
    true
  end

# Find sq coords in a direction

  def ul_diag(shift, location = self.location)
    up_coord = up(shift, location)
    return false unless up_coord
    left(shift, up_coord)
  end

  def ur_diag(shift, location = self.location)
    up_coord = up(shift, location)
    return false unless up_coord
    right(shift, up_coord)
  end

  def dl_diag(shift, location = self.location)
    down_coord = down(shift, location)
    return false unless down_coord
    left(shift, down_coord)
  end

  def dr_diag(shift, location = self.location)
    down_coord = down(shift, location)
    return false unless down_coord
    right(shift, down_coord)
  end

  def up(shift, location = self.location)
    return north(shift, location) if @color == 'white'
    return south(shift, location) if @color == 'black'
  end

  def down(shift, location = self.location)
    return north(shift, location) if @color == 'black'
    return south(shift, location) if @color == 'white'
  end

  def left(shift, location = self.location)
    return west(shift, location) if @color == 'white'
    return east(shift, location) if @color == 'black'
  end

  def right(shift, location = self.location)
    return west(shift, location) if @color == 'black'
    return east(shift, location) if @color == 'white'
  end

  def north(shift, location = self.location)
    new_loc = location[0] + (location[1].to_i + shift).to_s
    return false unless /^[a-h][1-8]$/i.match?(new_loc)
    return new_loc
  end

  def south(shift, location = self.location)
    new_loc = location[0] + (location[1].to_i - shift).to_s
    return false unless /^[a-h][1-8]$/i.match?(new_loc)
    return new_loc
  end

  def west(shift, location = self.location)
    new_loc = (location[0].ord - shift).chr + location[1]
    return false unless /^[a-h][1-8]$/i.match?(new_loc)
    return new_loc
  end

  def east(shift, location = self.location)
    new_loc = (location[0].ord + shift).chr + location[1]
    return false unless /^[a-h][1-8]$/i.match?(new_loc)
    return new_loc
  end

  def nw_diag(shift, location = self.location, horz_shift = shift)
    n_coord = north(shift, location)
    return false unless n_coord
    west(horz_shift, n_coord)
  end

  def ne_diag(shift, location = self.location, horz_shift = shift)
    n_coord = north(shift, location)
    return false unless n_coord
    east(horz_shift, n_coord)
  end

  def sw_diag(shift, location = self.location, horz_shift = shift)
    s_coord = south(shift, location)
    return false unless s_coord
    west(horz_shift, s_coord)
  end

  def se_diag(shift, location = self.location, horz_shift = shift )
    s_coord = south(shift, location)
    return false unless s_coord
    east(horz_shift, s_coord)
  end
  
  # Traverse sqs in a direction
  def traverse_for_moves(board)
    moves = []
    steps = 1
    loop do
      sq_coords = yield(steps)
      break unless sq_coords
      sq_contents = board.sq(sq_coords)
      if open?(sq_contents)
        moves << sq_coords
        steps += 1
      elsif my_opponent?(sq_contents)
        moves << sq_coords
        break
      else
        break
      end
    end
    moves
  end

  def traverse_orthogonally_for_moves(board)
    up_moves = traverse_for_moves(board) { |steps| up(steps)}
    down_moves = traverse_for_moves(board) { |steps| down(steps)}
    left_moves = traverse_for_moves(board) { |steps| left(steps)}
    right_moves = traverse_for_moves(board) { |steps| right(steps)}
    up_moves + down_moves + left_moves + right_moves
  end

  def traverse_diagonally_for_moves(board)
    ul_moves = traverse_for_moves(board) {|steps| ul_diag(steps)}
    ur_moves = traverse_for_moves(board) {|steps| ur_diag(steps)}
    dl_moves = traverse_for_moves(board) {|steps| dl_diag(steps)}
    dr_moves = traverse_for_moves(board) {|steps| dr_diag(steps)}

    ul_moves + ur_moves + dl_moves + dr_moves
  end
end