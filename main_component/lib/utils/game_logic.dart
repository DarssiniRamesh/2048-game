import 'dart:math';

import '../models/game_board.dart';
import '../models/position.dart';
import '../models/tile.dart';

/// Utility class that provides core game mechanics for the 2048 game.
/// 
/// This class contains methods for moving tiles in different directions,
/// merging tiles with the same value, generating new tiles, calculating scores,
/// and checking game over conditions.
class GameLogic {
  static const int boardSize = 4; // Standard 2048 game board size
  static const int winValue = 2048; // Winning tile value
  
  /// Random number generator for tile generation
  final Random _random = Random();

  /// Creates a new game board with two random tiles
  /// 
  /// Returns a new GameBoard instance initialized with two random tiles
  GameBoard createNewGame() {
    return GameBoard.newGame();
  }

  /// Moves tiles in the specified direction and returns the new game board
  /// 
  /// This is the main game logic function that handles moving tiles in a direction,
  /// merging tiles with the same value, and generating a new tile after the move.
  /// 
  /// Returns the updated GameBoard after the move, or the same board if no move is possible.
  GameBoard moveTiles(GameBoard board, Direction direction) {
    // If no move is possible in this direction, return the same board
    if (!board.canMoveInDirection(direction)) {
      return board;
    }
    
    // Move tiles in the specified direction
    return board.move(direction);
  }

  /// Generates a new tile on the board at a random empty position
  /// 
  /// The new tile will have a value of 2 (90% chance) or 4 (10% chance)
  /// Returns the updated GameBoard with the new tile, or the same board if no empty positions
  GameBoard generateNewTile(GameBoard board) {
    if (!board.canInsertTile()) {
      return board; // No empty positions available
    }
    
    final emptyPositions = board.getEmptyPositions();
    final position = emptyPositions[_random.nextInt(emptyPositions.length)];
    
    // 90% chance of 2, 10% chance of 4
    final value = _random.nextDouble() < 0.9 ? 2 : 4;
    
    final newTile = Tile(
      value: value,
      position: position,
      isNew: true,
    );
    
    return GameBoard(
      tiles: [...board.tiles, newTile],
      gameOver: board.gameOver,
      won: board.won,
      score: board.score,
      moves: board.moves,
    );
  }

  /// Checks if the game is over (no more moves possible)
  /// 
  /// Returns true if the game is over, false otherwise
  bool isGameOver(GameBoard board) {
    return board.isGameOver();
  }

  /// Checks if the player has won (has a tile with value 2048 or higher)
  /// 
  /// Returns true if the player has won, false otherwise
  bool hasWon(GameBoard board) {
    return board.hasWon();
  }

  /// Calculates the score for a move based on merged tiles
  /// 
  /// When tiles merge, the score increases by the value of the new tile
  /// Returns the score for the move
  int calculateMoveScore(List<Tile> beforeTiles, List<Tile> afterTiles) {
    int score = 0;
    
    // Find merged tiles (tiles that exist in afterTiles but not in beforeTiles with isMerged=true)
    for (final tile in afterTiles) {
      if (tile.isMerged) {
        score += tile.value;
      }
    }
    
    return score;
  }

  /// Gets the highest tile value on the board
  /// 
  /// Returns the value of the highest tile on the board
  int getHighestTileValue(GameBoard board) {
    if (board.tiles.isEmpty) return 0;
    
    return board.tiles.map((tile) => tile.value).reduce((a, b) => a > b ? a : b);
  }

  /// Checks if a specific move is valid
  /// 
  /// Returns true if the move is valid, false otherwise
  bool isMoveValid(GameBoard board, Direction direction) {
    return board.canMoveInDirection(direction);
  }

  /// Gets a list of all valid moves for the current board state
  /// 
  /// Returns a list of valid directions that tiles can be moved
  List<Direction> getValidMoves(GameBoard board) {
    final validMoves = <Direction>[];
    
    for (final direction in Direction.values) {
      if (board.canMoveInDirection(direction)) {
        validMoves.add(direction);
      }
    }
    
    return validMoves;
  }

  /// Resets the game to a new game state
  /// 
  /// Returns a new GameBoard instance for a new game
  GameBoard resetGame() {
    return createNewGame();
  }

  /// Simulates a move without actually updating the game state
  /// 
  /// This is useful for AI or hint systems to evaluate potential moves
  /// Returns what the board would look like after the move
  GameBoard simulateMove(GameBoard board, Direction direction) {
    if (!board.canMoveInDirection(direction)) {
      return board;
    }
    
    // Create a copy of the board and simulate the move
    final movedBoard = board.move(direction);
    
    // Don't add a random tile for simulation
    return GameBoard(
      tiles: movedBoard.tiles,
      gameOver: movedBoard.gameOver,
      won: movedBoard.won,
      score: movedBoard.score,
      moves: movedBoard.moves,
    );
  }

  /// Evaluates the current board state and returns a score
  /// 
  /// This can be used for AI or hint systems to evaluate the board state
  /// Higher scores indicate better board states
  double evaluateBoard(GameBoard board) {
    if (board.gameOver) return -double.infinity;
    if (board.won) return double.infinity;
    
    // Base score is the current game score
    double score = board.score.toDouble();
    
    // Bonus for empty tiles (more empty tiles is better)
    final emptyPositions = board.getEmptyPositions();
    score += emptyPositions.length * 10;
    
    // Bonus for highest tile value
    final highestValue = getHighestTileValue(board);
    score += highestValue;
    
    // Bonus for having high value tiles in corners
    for (final corner in [
      Position(0, 0),
      Position(0, boardSize - 1),
      Position(boardSize - 1, 0),
      Position(boardSize - 1, boardSize - 1)
    ]) {
      final tile = board.getTileAtPosition(corner);
      if (tile != null) {
        score += tile.value * 0.5;
      }
    }
    
    return score;
  }

  /// Gets the best move for the current board state
  /// 
  /// This can be used for AI or hint systems
  /// Returns the best direction to move, or null if no valid moves
  Direction? getBestMove(GameBoard board) {
    final validMoves = getValidMoves(board);
    if (validMoves.isEmpty) return null;
    
    Direction? bestMove;
    double bestScore = -double.infinity;
    
    for (final direction in validMoves) {
      final newBoard = simulateMove(board, direction);
      final score = evaluateBoard(newBoard);
      
      if (score > bestScore) {
        bestScore = score;
        bestMove = direction;
      }
    }
    
    return bestMove;
  }

  /// Checks if two tiles can be merged
  /// 
  /// Returns true if the tiles have the same value and neither is already merged
  bool canMergeTiles(Tile tile1, Tile tile2) {
    return tile1.value == tile2.value && !tile1.isMerged && !tile2.isMerged;
  }

  /// Gets the tile at a specific position on the board
  /// 
  /// Returns the tile at the position, or null if no tile exists there
  Tile? getTileAtPosition(GameBoard board, Position position) {
    return board.getTileAtPosition(position);
  }

  /// Gets a list of all tiles on the board
  /// 
  /// Returns a list of all tiles on the board
  List<Tile> getAllTiles(GameBoard board) {
    return board.tiles;
  }

  /// Gets a 2D representation of the board as a matrix of tile values
  /// 
  /// Empty positions are represented as 0
  /// Returns a 2D list of integers representing the board
  List<List<int>> getBoardMatrix(GameBoard board) {
    final matrix = List.generate(
      boardSize,
      (_) => List.filled(boardSize, 0),
    );
    
    for (final tile in board.tiles) {
      matrix[tile.position.row][tile.position.column] = tile.value;
    }
    
    return matrix;
  }

  /// Converts a direction to a user-friendly string
  /// 
  /// Returns a string representation of the direction
  String directionToString(Direction direction) {
    switch (direction) {
      case Direction.up:
        return 'Up';
      case Direction.right:
        return 'Right';
      case Direction.down:
        return 'Down';
      case Direction.left:
        return 'Left';
    }
  }

  /// Gets the opposite direction
  /// 
  /// Returns the opposite direction
  Direction getOppositeDirection(Direction direction) {
    switch (direction) {
      case Direction.up:
        return Direction.down;
      case Direction.right:
        return Direction.left;
      case Direction.down:
        return Direction.up;
      case Direction.left:
        return Direction.right;
    }
  }
}
