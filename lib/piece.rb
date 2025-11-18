class Piece
  attr_accessor :color, :name, :has_moved, :rank, :file, :can_move

  def initialize(color, rank, file, name, has_moved = false)
    @color = color
    @name = name
    @has_moved = has_moved
    @rank = rank
    @file = file
  end

  def can_move_to?(dest_r_i, dest_f_i, board)
  end

  def up_down(start_val, end_val)
    if start_val <= end_val
      start_val.upto(end_val) { |i| yield i }
    else
      start_val.downto(end_val) { |i| yield i }
    end
  end
  
  def move(dest_r_i, dest_f_i, board)
    board.grid[dest_r_i][dest_f_i] = board.grid[@rank][@file]
    board.grid[@rank][@file] = nil
    @rank = dest_r_i
    @file = dest_f_i
    @has_moved = true
  end

  def does_capture?(dest_r_i, dest_f_i, board)
    destination = board.grid[dest_r_i][dest_f_i]

    if destination.nil?
      return false
    elsif destination.color != @color
      return true
    else
      return false
    end
  end

  def check?(dest_r_i, dest_f_i, board)
    destination = board.grid[dest_r_i][dest_f_i]

    if destination.name == 'K' && destination.color != @color && !check_mate?(dest_r_i, dest_f_i, board)
      return true
    else
      return false
    end
  end

  def check_mate?(dest_r_i, dest_f_i, board)
  end
end

class Pawn < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)

  end

  def promote(promotion, rank, file, board)
    board.grid[rank][file] = case promotion
    when 'R'
      Rook.new(@color, rank, file, 'R', true)
    when 'N'
      Knight.new(@color, rank, file, 'N', true)
    when 'B'
      Bishop.new(@color, rank, file, 'B', true)
    when 'Q'
      Queen.new(@color, rank, file, 'Q', true)
    end
  end
end

class Rook < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)
    result = false
    valid_input = true

    if @rank == dest_r_i
      up_down(@file, dest_f_i) do |i|
        if i == @file
        elsif i == dest_f_i && valid_input
          if board.grid[@rank][i].nil? || board.grid[@rank][i].color != @color
            result = true
          else
            valid_input = false
          end
        else
          valid_input = false unless board.grid[@rank][i].nil?
        end
      end
    elsif @file == dest_f_i
      up_down(@rank, dest_r_i) do |i|
        if i == @rank
        elsif i == dest_r_i && valid_input
          if board.grid[i][@file].nil? || board.grid[i][@file].color != @color
            result = true
          else
            valid_input = false
          end
        else
          valid_input = false unless board.grid[i][@file].nil?
        end
      end
    else
      valid_input = false
    end

    return result
  end
end

class Knight < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)

  end
end

class Bishop < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)

  end
end

class Queen < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)

  end
end

class King < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)

  end
end
