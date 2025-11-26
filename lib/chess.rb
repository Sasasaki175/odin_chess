class Chess
  def initialize
    @board = Board.new
    @turn_player = 'white'
    @winner = nil
    @valid_input = true
  end

  def play_game
    @board.show
    puts 'Use Long algebraic e.g. Ng1f3, Bb5xc6, Bf8b4+'
    
    loop do
      case @turn_player
      when 'white'
        puts "#{@turn_player}♙ players turn."
      when 'black'
        puts "#{@turn_player}♟ players turn."
      end

      loop do
        @valid_input = true
        notation = gets.chomp

        if notation.match(/\A(?:O-O-O|O-O|[KQRBN]?[a-h][1-8]x?[a-h][1-8](?:=[QRBN])?)(?:\+|#)?\z/)
          move_piece(notation)
        else
          @valid_input = false
        end

        break if @valid_input

        puts 'Invalid input'
      end

      @board.show
      break unless @winner.nil?

      if @turn_player == 'white'
        @turn_player = 'black'
      else
        @turn_player = 'white'
      end
    end
  end

  def move_piece(notation)
    if notation == 'O-O' || notation == 'O-O-O'
      
    else
      start_r_i, start_f_i, dest_r_i, dest_f_i, promotion = get_coordinates_from_notation(notation)
      # Gets the piece from the board
      move_piece = @board.grid[start_r_i][start_f_i]

      if move_piece.nil?
        @valid_input = false
        return
      end

      capture_notation = notation.include?('x')
      check_notation = notation.include?('+')
      check_mate_notation = notation.include?('#')
      # Checks if the Piece is a pawn and the notation starts with a-h
      is_pawn = (move_piece.name == 'P' && ('a'..'h').include?(notation[0]))

      # Checks the color of the piece matches the turn player.
      # Checks if the starting square isn't the same as the destination
      if move_piece.color == @turn_player &&
         (move_piece.name == notation[0] || is_pawn) &&
         [start_r_i, start_f_i] != [dest_r_i, dest_f_i]
        @valid_input = move_piece.can_move_to?(dest_r_i, dest_f_i, @board) &&
                       (capture_notation == move_piece.does_capture?(dest_r_i, dest_f_i, @board)) &&
                       (promotion.nil? || (is_pawn && [0, 7].include?(dest_r_i))) && 
                       (check_notation == move_piece.check?(dest_r_i, dest_f_i, @board))

        if @valid_input
          move_piece.move(dest_r_i, dest_f_i, @board)
          move_piece.promote(promotion, dest_r_i, dest_f_i, @board) if !promotion.nil? && is_pawn
        end
      else
        @valid_input = false
      end
    end
  end

  # Giving the method a notation would return an array with indexes for the board
  def get_coordinates_from_notation(notation)
    mov = notation.start_with?('R', 'N', 'B', 'Q', 'K') ? notation[1..-1].delete('x+#') : notation.delete('x+#')

    start_file_i = mov[0].ord - 97
    start_rank_i = 8 - mov[1].to_i
    dest_file_i = mov[2].ord - 97
    dest_rank_i = 8 - mov[3].to_i
    promotion = mov[5]

    [start_rank_i, start_file_i, dest_rank_i, dest_file_i, promotion]
  end
end
