class Piece
  attr_accessor :color, :name, :has_moved, :rank, :file, :en_passant_eligible, :perform_en_passant

  KING_MOVE_SET = [
                    { rank: 1, file: 1 },
                    { rank: 1, file: 0 },
                    { rank: 1, file: -1 },
                    { rank: 0, file: 1 },
                    { rank: 0, file: -1 },
                    { rank: -1, file: 1 },
                    { rank: -1, file: 0 },
                    { rank: -1, file: -1 }
                  ]

  def initialize(color, rank, file, name, has_moved = false)
    @color = color
    @rank = rank
    @file = file
    @name = name
    @has_moved = has_moved
    @capture = false
    @en_passant_eligible = false
    @perform_en_passant = false
  end

  def can_move_to?(dest_r_i, dest_f_i, board)
  end

  def can_move_cardinal?(dest_r_i, dest_f_i, board)
    @capture = false

    if @rank == dest_r_i
      up_down(@file, dest_f_i) do |i|
        if i == @file
        elsif i == dest_f_i
          if board.grid[@rank][i].nil?
            return true
          elsif board.grid[@rank][i].color != @color
            @capture = true
            return true
          else
            return false
          end
        else
          return false unless board.grid[@rank][i].nil?
        end
      end
    elsif @file == dest_f_i
      up_down(@rank, dest_r_i) do |i|
        if i == @rank
        elsif i == dest_r_i
          if board.grid[i][@file].nil?
            return true
          elsif board.grid[i][@file].color != @color
            @capture = true
            return true
          else
            return false
          end
        else
          return false unless board.grid[i][@file].nil?
        end
      end
    else
      return false
    end

    return false
  end

  def can_move_intercardinal?(dest_r_i, dest_f_i, board)
    @capture = false

    rank_dif = dest_r_i - @rank
    file_dif = dest_f_i - @file

    if rank_dif.abs == file_dif.abs
      up_down(@rank, dest_r_i) do |i|
        if i == @rank
        elsif i == dest_r_i
          if board.grid[i][dest_f_i].nil?
            return true
          elsif board.grid[i][dest_f_i].color != @color
            @capture = true
            return true
          else
            return false
          end
        else
          cur_file = ((i - @rank) / (file_dif / rank_dif)) + @file
          return false unless board.grid[i][cur_file].nil?
        end
      end
    else
      return false
    end

    return false
  end

  def up_down(start_val, end_val)
    if start_val <= end_val
      start_val.upto(end_val) { |i| yield i }
    else
      start_val.downto(end_val) { |i| yield i }
    end
  end
  
  def move(dest_r_i, dest_f_i, board)
    board.grid.flatten.compact.each do |piece|
      piece.en_passant_eligible = false
    end

    if board.grid[@rank][@file].name == '' && @has_moved == false && (dest_r_i - @rank).abs == 2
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
  end

  def check?(dest_r_i, dest_f_i, board, promotion = nil)
    check_pre_temp_move = save_before_temp_move(dest_r_i, dest_f_i, board, board.grid[@rank][@file])

    if promotion
      promote(promotion, @rank, @file, board)
      promoted_pawn = board.grid[@rank][@file]
      promoted_result = promoted_pawn.check?(dest_r_i, dest_f_i, board)
      board.grid[@rank][@file] = check_pre_temp_move[:piece]
      return promoted_result
    end

    move(dest_r_i, dest_f_i, board)

    opponent_king = board.grid.flatten.compact.find { |piece| piece.color != @color && piece.name == 'K' }

    result = can_move_to?(opponent_king.rank, opponent_king.file, board)

    reverse_temp_move(dest_r_i, dest_f_i, board, check_pre_temp_move)

    return result
  end

  def checkmate?(dest_r_i, dest_f_i, board, promotion = nil)
    mate_pre_temp_move = save_before_temp_move(dest_r_i, dest_f_i, board, board.grid[@rank][@file])

    if promotion
      promote(promotion, @rank, @file, board)
      promoted_pawn = board.grid[@rank][@file]
      promoted_result = promoted_pawn.checkmate?(dest_r_i, dest_f_i, board)
      board.grid[@rank][@file] = mate_pre_temp_move[:piece]
      return promoted_result
    end

    result = false
    move(dest_r_i, dest_f_i, board)

    opponent_king = board.grid.flatten.compact.find { |piece| piece.color != @color && piece.name == 'K' }

    if opponent_king && can_move_to?(opponent_king.rank, opponent_king.file, board)
      opponent_pieces = board.grid.flatten.compact.select { |p| p.color != @color }

      result = true

      # Checks every opponent move possible
      board.grid.each_with_index do |r, r_i|
        r.each_with_index do |s, f_i|
          opponent_pieces.each do |p|
            if p.can_move_to?(r_i, f_i, board)
              opp_pre_temp_move = save_before_temp_move(r_i, f_i, board, p)

              p.move(r_i, f_i, board)

              player_pieces = board.grid.flatten.compact.select { |p| p.color == @color }

              # Checks if the opponent move prevents checkmate
              capture_king = player_pieces.any? do |p_p|
                p_p.can_move_to?(opponent_king.rank, opponent_king.file, board)
              end

              result = false unless capture_king

              reverse_temp_move(r_i, f_i, board, opp_pre_temp_move)
            end
          end
        end
      end
    end

    reverse_temp_move(dest_r_i, dest_f_i, board, mate_pre_temp_move)

    return result
  end

  def does_capture?(dest_r_i, dest_f_i, board)
    can_move_to?(dest_r_i, dest_f_i, board)
    return @capture
  end

  def save_before_temp_move(dest_r_i, dest_f_i, board, move_piece)
    en_passant_eligible_piece = board.grid.flatten.compact.find { |p| p.en_passant_eligible }

    {
      destination: board.grid[dest_r_i][dest_f_i],
      piece: move_piece,
      move_piece_rank: move_piece.rank,
      move_piece_file: move_piece.file,
      first_move: move_piece.has_moved,
      en_passant_save: en_passant_eligible_piece
    }
  end

  def reverse_temp_move(dest_r_i, dest_f_i, board, save)
    save[:en_passant_save].en_passant_eligible = true if save[:en_passant_save]

    moved_piece = save[:piece]
    moved_piece.rank = save[:move_piece_rank]
    moved_piece.file = save[:move_piece_file]
    moved_piece.has_moved = save[:first_move]
    board.grid[moved_piece.rank][moved_piece.file] = moved_piece
    board.grid[dest_r_i][dest_f_i] = save[:destination]
  end
end

class Pawn < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)
    @capture = false
    destination = board.grid[dest_r_i][dest_f_i]
    @perform_en_passant = false
    adjacent_piece_en_passant_eligible = false
    moves_one_rank = (@rank - dest_r_i == 1 && @color == 'white') || (dest_r_i - @rank == 1 && @color == 'black')
    moves_two_ranks = ((@rank - dest_r_i == 2 && @color == 'white' && board.grid[dest_r_i + 1][dest_f_i].nil?) || (dest_r_i - @rank == 2 && @color == 'black' && board.grid[dest_r_i - 1][dest_f_i].nil?)) && !@has_moved
    adjacent_piece_en_passant_eligible = (@color == 'white' && dest_r_i == 6 && !board.grid[dest_r_i + 1][dest_f_i].nil? && board.grid[dest_r_i + 1][dest_f_i].en_passant_eligible) || (@color == 'black' && dest_r_i == 3 && !board.grid[dest_r_i - 1][dest_f_i].nil? && board.grid[dest_r_i - 1][dest_f_i].en_passant_eligible)
    
    if destination.nil?
      if (moves_one_rank || moves_two_ranks) && @file == dest_f_i
        return true
      elsif moves_one_rank && (@file - dest_f_i).abs == 1 && adjacent_piece_en_passant_eligible
        @perform_en_passant = true
        @capture = true
        return true
      else
        return false
      end
    elsif destination.color != @color && moves_one_rank && (@file - dest_f_i).abs == 1
      @capture = true
      return true
    else
      return false
    end

    return false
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
    return can_move_cardinal?(dest_r_i, dest_f_i, board)
  end
end

class Knight < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)
    @capture = false

    rank_dif = dest_r_i - @rank
    file_dif = dest_f_i - @file

    if (rank_dif.abs == 2 && file_dif.abs == 1) || (rank_dif.abs == 1 && file_dif.abs == 2)
      if board.grid[dest_r_i][dest_f_i].nil?
        return true
      elsif board.grid[dest_r_i][dest_f_i].color != @color
        @capture = true
        return true
      else
        return false
      end
    else
      return false
    end

    return false
  end
end

class Bishop < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)
    return can_move_intercardinal?(dest_r_i, dest_f_i, board)
  end
end

class Queen < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)
    return can_move_cardinal?(dest_r_i, dest_f_i, board) || can_move_intercardinal?(dest_r_i, dest_f_i, board)
  end
end

class King < Piece
  def can_move_to?(dest_r_i, dest_f_i, board)
    @capture = false

    rank_dif = dest_r_i - @rank
    file_dif = dest_f_i - @file

    if rank_dif.abs <= 1 && file_dif.abs <= 1
      if board.grid[dest_r_i][dest_f_i].nil?
        if !can_get_captured?(dest_r_i, dest_f_i, board)
          return true
        else
          return false
        end
      elsif board.grid[dest_r_i][dest_f_i].color != @color
        if !can_get_captured?(dest_r_i, dest_f_i, board)
          @capture = true
          return true
        else
          return false
        end
      else
        return false
      end
    else
      return false
    end

    return false
  end

  def can_get_captured?(dest_r_i, dest_f_i, board)
    result = false

    destination = board.grid[dest_r_i][dest_f_i]
    board.grid[dest_r_i][dest_f_i] = board.grid[@rank][@file]
    board.grid[@rank][@file] = nil

    result = board.grid.flatten.compact.any? do |piece|
      piece.can_move_to?(dest_r_i, dest_f_i, board)
    end

    board.grid[@rank][@file] = board.grid[dest_r_i][dest_f_i]
    board.grid[dest_r_i][dest_f_i] = destination
    
    return result
  end
end
