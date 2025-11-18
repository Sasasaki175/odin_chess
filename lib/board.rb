class Board
  attr_accessor :grid

  def initialize
    @grid = Array.new(8) { Array.new(8) }

    @grid[1][0] = Pawn.new('black', 1, 0, 'P')
    @grid[1][1] = Pawn.new('black', 1, 1, 'P')
    @grid[1][2] = Pawn.new('black', 1, 2, 'P')
    @grid[1][3] = Pawn.new('black', 1, 3, 'P')
    @grid[1][4] = Pawn.new('black', 1, 4, 'P')
    @grid[1][5] = Pawn.new('black', 1, 5, 'P')
    @grid[1][6] = Pawn.new('black', 1, 6, 'P')
    @grid[1][7] = Pawn.new('black', 1, 7, 'P')
    @grid[0][0] = Rook.new('black', 0, 0, 'R')
    @grid[0][7] = Rook.new('black', 0, 7, 'R')
    @grid[0][1] = Knight.new('black', 0, 1, 'N')
    @grid[0][6] = Knight.new('black', 0, 6, 'N')
    @grid[0][2] = Bishop.new('black', 0, 2, 'B')
    @grid[0][5] = Bishop.new('black', 0, 5, 'B')
    @grid[0][3] = Queen.new('black', 0, 3, 'Q')
    @grid[0][4] = King.new('black', 0, 4, 'K')
    @grid[6][0] = Pawn.new('white', 6, 0, 'P')
    @grid[6][1] = Pawn.new('white', 6, 1, 'P')
    @grid[6][2] = Pawn.new('white', 6, 2, 'P')
    @grid[6][3] = Pawn.new('white', 6, 3, 'P')
    @grid[6][4] = Pawn.new('white', 6, 4, 'P')
    @grid[6][5] = Pawn.new('white', 6, 5, 'P')
    @grid[6][6] = Pawn.new('white', 6, 6, 'P')
    @grid[6][7] = Pawn.new('white', 6, 7, 'P')
    @grid[7][0] = Rook.new('white', 7, 0, 'R')
    @grid[7][7] = Rook.new('white', 7, 7, 'R')
    @grid[7][1] = Knight.new('white', 7, 1, 'N')
    @grid[7][6] = Knight.new('white', 7, 6, 'N')
    @grid[7][2] = Bishop.new('white', 7, 2, 'B')
    @grid[7][5] = Bishop.new('white', 7, 5, 'B')
    @grid[7][3] = Queen.new('white', 7, 3, 'Q')
    @grid[7][4] = King.new('white', 7, 4, 'K')
  end

  def show
    @grid.each_with_index do |r, i|
      rank = 8 - i

      puts  '------------------------------------------'
      print "#{rank}|"
      
      r.each do |p|
        if p.nil?
          print '    |'
        else
          print " #{get_unicode_symbol(p)}  |"
        end
      end

      puts
    end

    puts '---a----b----c----d----e----f----g----h---'
  end

  def get_unicode_symbol(piece)
    case piece.color
    when 'white'
      case piece.name
      when 'P'
        return '♙'
      when 'R'
        return '♖'
      when 'N'
        return '♘'
      when 'B'
        return '♗'
      when 'Q'
        return '♕'
      when 'K'
        return '♔'
      end
    when 'black'
      case piece.name
      when 'P'
        return '♟'
      when 'R'
        return '♜'
      when 'N'
        return '♞'
      when 'B'
        return '♝'
      when 'Q'
        return '♛'
      when 'K'
        return '♚'
      end
    end
  end
end
