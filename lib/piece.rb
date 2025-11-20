class Piece
  attr_accessor :color, :name, :has_moved, :rank, :file, :en_passant_eligible, :perform_en_passant

  def initialize(color, rank, file, name, has_moved = false)
    @color = color
    @name = name
    @has_moved = has_moved
    @rank = rank
    @file = file
    @en_passant_eligible = false
    @perform_en_passant = false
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
    if can_move_to?(dest_r_i, dest_f_i, board)
      board.grid.flatten.compact.each do |piece|
        piece.en_passant_eligible = false
      end

      if board.grid[@rank][@file].name == 'P' && @has_moved == false && (dest_r_i - @rank).abs == 2
        @en_passant_eligible = true
      end

      if @perform_en_passant
        if @color == 'white'
          board.grid[dest_r_i + 1][dest_f_i] = nil
        elsif @color == 'black'
          board.grid[dest_r_i - 1][dest_f_i] = nil
        end
      end

      board.grid[dest_r_i][dest_f_i] = board.grid[@rank][@file]
      board.grid[@rank][@file] = nil
      @rank = dest_r_i
      @file = dest_f_i
      @has_moved = true
    else
      puts "Can't move there."
    end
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
    result = false
    destination = board.grid[dest_r_i][dest_f_i]
    @perform_en_passant = false
    adjacent_piece_en_passant_eligible = false
    
    if destination.nil?
      moves_one_rank = (@rank - dest_r_i == 1 && @color == 'white') || (dest_r_i - @rank == 1 && @color == 'black')
      moves_two_ranks = ((@rank - dest_r_i == 2 && @color == 'white' && board.grid[dest_r_i + 1][dest_f_i].nil?) || (dest_r_i - @rank == 2 && @color == 'black' && board.grid[dest_r_i - 1][dest_f_i].nil?)) && !@has_moved
      adjacent_piece_en_passant_eligible = (@color == 'white' && !board.grid[dest_r_i + 1][dest_f_i].nil? && board.grid[dest_r_i + 1][dest_f_i].en_passant_eligible) || (@color == 'black' && !board.grid[dest_r_i - 1][dest_f_i].nil? && board.grid[dest_r_i - 1][dest_f_i].en_passant_eligible)

      if (moves_one_rank || moves_two_ranks) && @file == dest_f_i
        result = true
      elsif moves_one_rank && (@file - dest_f_i).abs == 1 && adjacent_piece_en_passant_eligible
        @perform_en_passant = true
        result = true
      else
        result = false
      end
    elsif destination.color != @color && moves_one_rank && (@file - dest_f_i).abs == 1
      result = true
    else
      result false
    end

    return result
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
