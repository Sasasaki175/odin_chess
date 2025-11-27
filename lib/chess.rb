class Chess
  def initialize
    @board = Board.new
    @turn_player = 'white'
    @check = false
    @winner = nil
    @valid_input = true
    @move_log = []
  end

  def play_game
    @board.show
    puts 'Use chess notaitons e.g. e4, Nf3, Bb5xc6, Bb4+, O-O-O'
    
    loop do
      @check = false

      case @turn_player
      when 'white'
        puts "#{@turn_player}♙ players turn."
      when 'black'
        puts "#{@turn_player}♟ players turn."
      end

      loop do
        @valid_input = true
        notation = gets.chomp
        move = parse_move(notation)

        if move
          @valid_input = move_piece(move)
        else
          @valid_input = false
        end

        if @valid_input
          @move_log << notation
          break
        end

        puts 'Invalid input'
      end

      @board.show
      puts 'Check' if @check

      break unless @winner.nil?

      @turn_player = @turn_player == 'white' ? 'black' : 'white'
    end
  end

  def parse_move(notation)
    # Strictly match only castling or valid move
    match = notation.match(/\A([KQRBN]?)([a-h]?)([1-8]?)(x?)([a-h][1-8])(=[QRBN])?([+#])?\z/)
    
    if notation.match(/\AO-O\z/)
      return { castling: true, king_side: true }
    elsif notation.match(/\AO-O-O\z/)
      return { castling: true, king_side: false }
    elsif match
      piece = match[1]
      source_file = match[2]
      source_rank = match[3]
      capture = match[4]
      destination = match[5]
      promotion = match[6]
      suffix = match[7]
      {
        castling: false,
        piece: piece,
        source_file: source_file,
        source_rank: source_rank,
        capture: capture,
        destination: destination,
        promotion: promotion,
        suffix: suffix,
      }
    else
      nil # invalid notation
    end
  end

  def move_piece(move)
    if move[:castling]
      return false
    end

    movement_i = get_square_indexes(move)
    dest_r_i = movement_i[:dest_r_i]
    dest_f_i = movement_i[:dest_f_i]
    promotion = move[:promotion]
    can_promote = false
    moving_piece = find_piece(move, movement_i)
    return false if moving_piece.nil?

    capture_notation = move[:capture] == 'x' ? true : false
    
    if moving_piece.can_move_to?(dest_r_i, dest_f_i, @board)
      return false unless moving_piece.does_capture?(dest_r_i, dest_f_i, @board) == capture_notation

      if promotion
        return false if ![0, 7].include?(dest_r_i) || moving_piece.name != '' || move[:piece] != ''
        can_promote = true
      end

      does_check = moving_piece.check?(dest_r_i, dest_f_i, @board)
      does_checkmate = moving_piece.checkmate?(dest_r_i, dest_f_i, @board)

      case move[:suffix]
      when '+'
        return false if !does_check || does_checkmate
        @check = true
      when '#'
        return false unless does_checkmate
      else
        return false if does_check || does_checkmate
      end

      moving_piece.move(dest_r_i, dest_f_i, @board)

      if can_promote
        moving_piece.promote(promotion[1], dest_r_i, dest_f_i, @board)
      end

      return true
    end

    return false
  end

  def find_piece(move, movement_i)
    candidates = @board.grid.flatten.compact.select do |p|
      p.color == @turn_player && 
      p.can_move_to?(movement_i[:dest_r_i], movement_i[:dest_f_i], @board) && 
      p.name == move[:piece].upcase
    end

    case candidates.length
    when 0
      return
    when 1
      return movement_i[:source_r_i] || movement_i[:source_f_i] ? nil : candidates[0]
    when 2
      if movement_i[:source_r_i] ^ movement_i[:source_f_i]
        rank_matched_pieces = candidates.select { |p| p.rank == movement_i[:source_r_i] }
        return rank_matched_pieces[0] if rank_matched_pieces.length == 1

        file_matched_pieces = candidates.select { |p| p.file == movement_i[:source_f_i] }
        return file_matched_pieces[0] if file_matched_pieces.length == 1
      end

      return
    when 3
      if movement[:source_r_i] && movement[:source_f_i]
        matched_piece = candidates.find { |p| p.rank == movement_i[:source_r_i] && p.file == movement_i[:source_f_i] }
        return matched_piece
      end

      return
    else
      return
    end
  end

  def get_square_indexes(move)
    destination_arr = move[:destination].split('')

    destination_rank_index = 8 - destination_arr[1].to_i
    destination_file_index = destination_arr[0].ord - 97

    source_rank_index = move[:source_rank] == '' ? nil : 8 - move[:source_rank].to_i
    source_file_index = move[:source_file] == '' ? nil : move[:source_file].ord - 97

    {
      dest_r_i: destination_rank_index,
      dest_f_i: destination_file_index,
      source_r_i: source_rank_index,
      source_f_i: source_file_index
    }
  end

  # def move_piece(notation)
  #   if notation == 'O-O' || notation == 'O-O-O'
      
  #   else
  #     start_r_i, start_f_i, dest_r_i, dest_f_i, promotion = get_coordinates_from_notation(notation)
  #     # Gets the piece from the board
  #     move_piece = @board.grid[start_r_i][start_f_i]

  #     if move_piece.nil?
  #       @valid_input = false
  #       return
  #     end

  #     capture_notation = notation.include?('x')
  #     check_notation = notation.include?('+')
  #     checkmate_notation = notation.include?('#')
  #     # Checks if the Piece is a pawn and the notation starts with a-h
  #     is_pawn = (move_piece.name == 'P' && ('a'..'h').include?(notation[0]))

  #     # Checks the color of the piece matches the turn player.
  #     # Checks if the starting square isn't the same as the destination
  #     if move_piece.color == @turn_player &&
  #        (move_piece.name == notation[0] || is_pawn) &&
  #        [start_r_i, start_f_i] != [dest_r_i, dest_f_i]
  #       @valid_input = move_piece.can_move_to?(dest_r_i, dest_f_i, @board) &&
  #                      (capture_notation == move_piece.does_capture?(dest_r_i, dest_f_i, @board)) &&
  #                      (promotion.nil? || (is_pawn && [0, 7].include?(dest_r_i))) && 
  #                      (checkmate_notation == move_piece.checkmate?(dest_r_i, dest_f_i, @board)) && 
  #                      (check_notation == (move_piece.check?(dest_r_i, dest_f_i, @board) && !move_piece.checkmate?(dest_r_i, dest_f_i, @board)))

  #       if @valid_input
  #         move_piece.move(dest_r_i, dest_f_i, @board)
  #         move_piece.promote(promotion, dest_r_i, dest_f_i, @board) if !promotion.nil? && is_pawn
  #       end
  #     else
  #       @valid_input = false
  #     end
  #   end
  # end

  # # Giving the method a notation would return an array with indexes for the board
  # def get_coordinates_from_notation(notation)
  #   mov = notation.start_with?('R', 'N', 'B', 'Q', 'K') ? notation[1..-1].delete('x+#') : notation.delete('x+#')

  #   start_file_i = mov[0].ord - 97
  #   start_rank_i = 8 - mov[1].to_i
  #   dest_file_i = mov[2].ord - 97
  #   dest_rank_i = 8 - mov[3].to_i
  #   promotion = mov[5]

  #   [start_rank_i, start_file_i, dest_rank_i, dest_file_i, promotion]
  # end
end
