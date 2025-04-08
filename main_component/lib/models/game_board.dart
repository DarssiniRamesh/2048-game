import 'dart:math';

import 'position.dart';
import 'tile.dart';

/// Enum representing the four possible move directions in the game.
enum Direction { up, right, down, left }

/// Represents the 2048 game board with a 4x4 grid of tiles.
class GameBoard {
  static const int size = 4; // Standard 2048 game board size
  static const int win = 2048; // Winning tile value

  final List<Tile> tiles;
  final bool gameOver;
  final bool won;
  final int score;
  final int moves;

  const GameBoard({
    this.tiles = const [],
    this.gameOver = false,
    this.won = false,
    this.score = 0,
    this.moves = 0,
  });

  /// Initialize a new game board with two random tiles
  factory GameBoard.newGame() {
    final board = GameBoard();
    final newBoard = board._addRandomTile()._addRandomTile();
    return newBoard;
  }

  /// Get the tile at the specified position, or null if no tile exists there
  Tile? getTileAtPosition(Position position) {
    if (!position.isValid()) return null;
    
    try {
      return tiles.firstWhere(
        (tile) => tile.position == position,
      );
    } catch (e) {
      return null;
    }
  }

  /// Get a list of all empty positions on the board
  List<Position> getEmptyPositions() {
    final positions = <Position>[];
    
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final position = Position(row, col);
        if (getTileAtPosition(position) == null) {
          positions.add(position);
        }
      }
    }
    
    return positions;
  }

  /// Check if a new tile can be inserted (if there are empty positions)
  bool canInsertTile() => getEmptyPositions().isNotEmpty;

  /// Add a random tile to the board (90% chance of 2, 10% chance of 4)
  GameBoard _addRandomTile() {
    if (!canInsertTile()) return this;
    
    final random = Random();
    final emptyPositions = getEmptyPositions();
    final position = emptyPositions[random.nextInt(emptyPositions.length)];
    
    // 90% chance of 2, 10% chance of 4
    final value = random.nextDouble() < 0.9 ? 2 : 4;
    
    final newTile = Tile(
      value: value,
      position: position,
      isNew: true,
    );
    
    return GameBoard(
      tiles: [...tiles, newTile],
      gameOver: gameOver,
      won: won,
      score: score,
      moves: moves,
    );
  }

  /// Check if any tiles can be moved in any direction
  bool canMoveTiles() {
    if (canInsertTile()) return true;
    
    // Check if any adjacent tiles have the same value (can be merged)
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final position = Position(row, col);
        final tile = getTileAtPosition(position);
        
        if (tile != null) {
          // Check right neighbor
          if (col < size - 1) {
            final rightPos = Position(row, col + 1);
            final rightTile = getTileAtPosition(rightPos);
            if (rightTile != null && rightTile.value == tile.value) {
              return true;
            }
          }
          
          // Check bottom neighbor
          if (row < size - 1) {
            final bottomPos = Position(row + 1, col);
            final bottomTile = getTileAtPosition(bottomPos);
            if (bottomTile != null && bottomTile.value == tile.value) {
              return true;
            }
          }
        }
      }
    }
    
    return false;
  }

  /// Check if tiles can be moved in the specified direction
  bool canMoveInDirection(Direction direction) {
    // For each tile, check if it can move in the specified direction
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        // Adjust iteration order based on direction to handle merges correctly
        final r = direction == Direction.down ? size - 1 - row : row;
        final c = direction == Direction.right ? size - 1 - col : col;
        
        final position = Position(r, c);
        final tile = getTileAtPosition(position);
        
        if (tile != null) {
          final targetPosition = _getTargetPosition(tile, direction);
          if (targetPosition != tile.position) {
            return true;
          }
        }
      }
    }
    
    return false;
  }

  /// Get the farthest position a tile can move in a direction
  Position _getFarthestPosition(Tile tile, Direction direction) {
    Position current = tile.position;
    Position? next = _getNextPosition(current, direction);
    
    while (next != null && getTileAtPosition(next) == null) {
      current = next;
      next = _getNextPosition(current, direction);
    }
    
    return current;
  }

  /// Get the next position in a direction, or null if out of bounds
  Position? _getNextPosition(Position position, Direction direction) {
    switch (direction) {
      case Direction.up:
        return position.row > 0 ? Position(position.row - 1, position.column) : null;
      case Direction.right:
        return position.column < size - 1 ? Position(position.row, position.column + 1) : null;
      case Direction.down:
        return position.row < size - 1 ? Position(position.row + 1, position.column) : null;
      case Direction.left:
        return position.column > 0 ? Position(position.row, position.column - 1) : null;
    }
  }

  /// Get the target position for a tile moving in a direction
  Position _getTargetPosition(Tile tile, Direction direction) {
    final farthest = _getFarthestPosition(tile, direction);
    final next = _getNextPosition(farthest, direction);
    
    if (next != null) {
      final nextTile = getTileAtPosition(next);
      if (nextTile != null && nextTile.value == tile.value && !nextTile.isMerged) {
        return next; // Can merge with the next tile
      }
    }
    
    return farthest; // Move to the farthest empty position
  }

  /// Move tiles in the specified direction and return the new game board
  GameBoard move(Direction direction) {
    if (!canMoveInDirection(direction)) {
      return this; // No move possible in this direction
    }
    
    int newScore = score;
    final newTiles = <Tile>[];
    final mergedPositions = <Position>{};
    
    // Process tiles in the correct order based on direction
    // For right and down, we need to process tiles from the edge inward
    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        // Adjust iteration order based on direction to handle merges correctly
        final r = direction == Direction.down ? size - 1 - row : row;
        final c = direction == Direction.right ? size - 1 - col : col;
        
        final position = Position(r, c);
        final tile = getTileAtPosition(position);
        
        if (tile != null) {
          final targetPosition = _getTargetPosition(tile, direction);
          
          if (targetPosition != tile.position) {
            final nextTile = getTileAtPosition(targetPosition);
            
            if (nextTile != null && nextTile.value == tile.value && !mergedPositions.contains(targetPosition)) {
              // Merge tiles
              final mergedTile = tile.merge(nextTile);
              newTiles.add(mergedTile);
              mergedPositions.add(targetPosition);
              
              // Update score
              newScore += mergedTile.value;
              
              // Check for win condition
              final hasWon = mergedTile.value >= win;
              if (hasWon) {
                return GameBoard(
                  tiles: [...newTiles, ...tiles.where((t) => 
                    t.position != tile.position && 
                    t.position != targetPosition && 
                    !mergedPositions.contains(t.position)
                  )],
                  gameOver: false,
                  won: true,
                  score: newScore,
                  moves: moves + 1,
                )._addRandomTile();
              }
            } else {
              // Move tile
              newTiles.add(tile.moveTo(targetPosition));
            }
          } else {
            // Tile doesn't move
            newTiles.add(tile);
          }
        }
      }
    }
    
    // Create new board with moved/merged tiles
    final movedBoard = GameBoard(
      tiles: newTiles,
      gameOver: false,
      won: false,
      score: newScore,
      moves: moves + 1,
    );
    
    // Add a new random tile
    final boardWithNewTile = movedBoard._addRandomTile();
    
    // Check if game is over
    final isGameOver = !boardWithNewTile.canMoveTiles();
    
    return GameBoard(
      tiles: boardWithNewTile.tiles,
      gameOver: isGameOver,
      won: false,
      score: newScore,
      moves: moves + 1,
    );
  }

  /// Check if the game is over (no moves possible)
  bool isGameOver() => !canMoveTiles();

  /// Check if the player has won (has a 2048 tile)
  bool hasWon() => tiles.any((tile) => tile.value >= win);

  /// Reset the game board
  GameBoard reset() => GameBoard.newGame();
}
