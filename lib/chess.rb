require 'yaml'

class Chess
  def initialize
    @board = Board.new
    @check = false
    @winner = nil
    @valid_input = true
    @move_log = []
    @loaded_moves = []
  end

  def play_game
    white_player = create_player('white')
    black_player = create_player('black')
    @turn_player = white_player

    start_game
    
    loop do
      if stalemate?
        puts "Stalemate."
        puts "It's a draw."
        break
      end

      if @loaded_moves == []
        case @turn_player.color
        when 'white'
          puts "#{@turn_player.color}♙ players turn."
        when 'black'
          puts "#{@turn_player.color}♟ players turn."
        end
      end

      loop do
        @valid_input = true
        
        if @loaded_moves != []
          notation = @loaded_moves.shift
        elsif @turn_player.cpu
          notation = cpu_create_random_move
          puts "CPU move: #{notation}"
        else
          notation = gets.chomp
        end

        case notation
        # when 'test'
        #   test
        #   @board.show
        #   puts 'Test mode.'
        #   next
        when 'save'
          save_game
          next
        else
          move = parse_move(notation)
        end

        @valid_input = move ? move_piece(move) : false

        if @valid_input
          @move_log << notation
          break
        end

        puts 'Invalid input.'
      end

      if @loaded_moves == []
        @board.show
        puts 'Check.' if @check
      end

      unless @winner.nil?
        case @turn_player.color
        when 'white'
          puts "#{@turn_player.color}♙ win's!"
        when 'black'
          puts "#{@turn_player.color}♟ win's!"
        end

        break
      end

      @turn_player = @turn_player.color == 'white' ? black_player : white_player
    end
  end

  def start_game
    loop do
      puts "New game:'N' Load game:'L'"
      game_mode = gets.chomp

      case game_mode.downcase
      when 'n'
        break
      when 'l'
        load_game
        return
      end
    end

    @board.show
    puts 'Use chess notations e.g. e4, Nf3, Bb5xc6, Bb4+, O-O-O.'
    puts "You can save the board state by typing 'save'."
  end

  def create_player(color)
      puts "Choose #{color} player"
      puts '1:HUMAN 2:CPU'

    loop do
      player = gets.chomp

      case player
      when '1'
        return Player.new(false, color)
        break
      when '2'
        return Player.new(true, color)
        break
      else
        puts "Invalid input"
      end
    end
  end

  def save_game
    save_data = { moves: @move_log }
    
    File.open("save.yml", "w") { |f| YAML.dump(save_data, f) }
    puts "Saved game."
  end

  def load_game
    loaded_data = YAML.load_file("save.yml")

    @loaded_moves = loaded_data[:moves]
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

  def move_piece(move, cpu_move_test = false)
    if move[:castling]
      return castling(move, cpu_move_test)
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

      does_check = can_promote ? moving_piece.check?(dest_r_i, dest_f_i, @board, promotion[1].upcase) : moving_piece.check?(dest_r_i, dest_f_i, @board)
      does_checkmate = can_promote ? moving_piece.checkmate?(dest_r_i, dest_f_i, @board, promotion[1].upcase) : moving_piece.checkmate?(dest_r_i, dest_f_i, @board)

      # Makes moves not escaping check invalid during check
      if @check
        check_pre_temp_move = moving_piece.save_before_temp_move(dest_r_i, dest_f_i, @board, moving_piece)
        
        moving_piece.move(dest_r_i, dest_f_i, @board)

        king = @board.grid.flatten.compact.find { |piece| piece.color == @turn_player.color && piece.name == 'K' }

        result = @board.grid.flatten.compact.any? do |p|
          p.color != @turn_player.color && p.can_move_to?(king.rank, king.file, @board)
        end

        moving_piece.reverse_temp_move(dest_r_i, dest_f_i, @board, check_pre_temp_move)

        return false if result
      end

      @check = false unless cpu_move_test

      case move[:suffix]
      when '+'
        return false if !does_check || does_checkmate
        @check = true unless cpu_move_test
      when '#'
        return false unless does_checkmate
        @winner = @turn_player.color
      else
        return false if does_check || does_checkmate
      end

      moving_piece.move(dest_r_i, dest_f_i, @board) unless cpu_move_test

      if can_promote && !cpu_move_test
        moving_piece.promote(promotion[1].upcase, dest_r_i, dest_f_i, @board)
      end

      return true
    end

    return false
  end

  def find_piece(move, movement_i)
    candidates = @board.grid.flatten.compact.select do |p|
      p.color == @turn_player.color && 
      p.can_move_to?(movement_i[:dest_r_i], movement_i[:dest_f_i], @board) && 
      p.name == move[:piece].upcase
    end

    case candidates.length
    when 0
      return
    when 1
      return (movement_i[:source_r_i] || movement_i[:source_f_i]) ? nil : candidates[0]
    when 2..
      if movement_i[:source_r_i].nil? != movement_i[:source_f_i].nil?
        rank_matched_pieces = candidates.select { |p| p.rank == movement_i[:source_r_i] }
        file_matched_pieces = candidates.select { |p| p.file == movement_i[:source_f_i] }

        return rank_matched_pieces[0] if rank_matched_pieces.length == 1
        return file_matched_pieces[0] if file_matched_pieces.length == 1
      end

      if movement_i[:source_r_i] && movement_i[:source_f_i]
        matched_piece = candidates.find { |p| p.rank == movement_i[:source_r_i] && p.file == movement_i[:source_f_i] }
        rank_matched_pieces = candidates.select { |p| p.rank == movement_i[:source_r_i] }
        file_matched_pieces = candidates.select { |p| p.file == movement_i[:source_f_i] }
        return matched_piece if rank_matched_pieces.length >= 2 && file_matched_pieces.length >= 2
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

  def castling(move, cpu_move_test = false)
    return false if @check

    case @turn_player.color
    when 'white'
      rank = 7
    when 'black'
      rank = 0
    end

    if move[:king_side]
      rook_f = 7
      king_dest_f = 6
      rook_dest_f = 5
    else
      rook_f = 0
      king_dest_f = 2
      rook_dest_f = 3
    end

    king = @board.grid[rank][4]
    rook = @board.grid[rank][rook_f]

    if king.nil? || king.name != 'K' || king.has_moved || rook.nil? || rook.name != 'R' || rook.has_moved
      return false
    end

    files = move[:king_side] ? [5, 6] : [1, 2, 3]
    has_pieces_between = files.any? { |f| !@board.grid[rank][f].nil? }

    opponent_pieces = @board.grid.flatten.compact.select { |p| p.color != @turn_player.color }

    king_castling_squares_attacked = opponent_pieces.any? do |p|
      files.any? do |f|
        square_between = @board.grid[rank][f]
        @board.grid[rank][f] = Pawn.new(@turn_player.color, rank, f, '') if @board.grid[rank][f].nil?
        result = p.can_move_to?(rank, f, @board)
        @board.grid[rank][f] = square_between

        result
      end
    end

    if has_pieces_between || king_castling_squares_attacked
      return false
    end

    unless cpu_move_test
      @board.grid[rank][king_dest_f] = king
      @board.grid[rank][rook_dest_f] = rook
      
      king.rank, king.file = [rank, king_dest_f]
      rook.rank, rook.file = [rank, rook_dest_f]
      king.has_moved = true
      rook.has_moved = true

      @board.grid[rank][4] = nil
      @board.grid[rank][rook_f] = nil
    end
    
    return true
  end

  def stalemate?
    return false if @check

    player_pieces = @board.grid.flatten.compact.select { |p| p.color == @turn_player.color }

    @board.grid.each_with_index do |rank, r_i|
      rank.each_with_index do |square, f_i|
        player_pieces.each do |p|
          return false if p.can_move_to?(r_i, f_i, @board)
        end
      end
    end

    return true
  end

  def cpu_create_random_move
    possible_moves = []

    piece_symbol = ['', 'K', 'Q', 'R', 'B', 'N']
    source_file = ['', 'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h']
    source_rank = ['', '1', '2', '3', '4', '5', '6', '7', '8']
    capture = ['', 'x']
    destination_file = %w(a b c d e f g h)
    destination_rank = %w(1 2 3 4 5 6 7 8)
    promotion = ['', '=Q', '=R', '=B', '=N']
    suffix = ['', '+', '#']

    combinations = piece_symbol.product(source_file, source_rank, capture, destination_file, destination_rank, promotion, suffix)
    combinations += [['O-O'], ['O-O-O']]

    puts "CPU making move..."

    combinations.each do |notation_arr|
      notation = notation_arr.join('')
      move = parse_move(notation)
      possible_moves << notation if move_piece(move, true)
    end

    return possible_moves.sample
  end

  # def test
  #   @board.grid.map! do |rank|
  #     rank.map! do |square|
  #       if square.nil? || square.name == 'K' || square.name == 'R'
  #         square
  #       else
  #         nil
  #       end
  #     end
  #   end

  #   @board.grid[3][0] = Queen.new('white', 3, 0, 'Q')
  #   @board.grid[5][0] = Queen.new('white', 5, 0, 'Q')
  #   @board.grid[5][2] = Queen.new('white', 5, 2, 'Q')
  # end
end
