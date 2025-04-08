import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_board.dart';
import '../utils/game_logic.dart';

/// Provider class that manages the game state for the 2048 game.
/// 
/// This provider is responsible for managing the game board state,
/// handling user moves, and tracking game status (ongoing, won, lost).
class GameProvider extends ChangeNotifier {
  // Game state
  GameBoard _board;
  final GameLogic _gameLogic = GameLogic();
  bool _isGameActive = false;
  bool _isAnimating = false;
  Direction? _lastMoveDirection;
  
  // Game statistics
  int _gamesPlayed = 0;
  int _gamesWon = 0;
  
  // Constants
  static const String _gamesPlayedKey = 'games_played';
  static const String _gamesWonKey = 'games_won';

  /// Constructor initializes a new game
  GameProvider() : _board = GameBoard.newGame() {
    _isGameActive = true;
    _loadGameStats();
  }

  /// Get the current game board
  GameBoard get board => _board;
  
  /// Check if the game is currently active (not over)
  bool get isGameActive => _isGameActive;
  
  /// Check if the game is currently animating a move
  bool get isAnimating => _isAnimating;
  
  /// Get the current score
  int get score => _board.score;
  
  /// Get the number of moves made
  int get moves => _board.moves;
  
  /// Check if the game is over
  bool get isGameOver => _board.gameOver;
  
  /// Check if the player has won
  bool get hasWon => _board.won;
  
  /// Get the last move direction
  Direction? get lastMoveDirection => _lastMoveDirection;
  
  /// Get the number of games played
  int get gamesPlayed => _gamesPlayed;
  
  /// Get the number of games won
  int get gamesWon => _gamesWon;

  /// Start a new game
  void newGame() {
    _board = GameBoard.newGame();
    _isGameActive = true;
    _lastMoveDirection = null;
    _gamesPlayed++;
    _saveGameStats();
    notifyListeners();
  }

  /// Move tiles in the specified direction
  /// 
  /// Returns true if the move was successful, false otherwise
  Future<bool> move(Direction direction) async {
    if (!_isGameActive || _isAnimating || !_gameLogic.isMoveValid(_board, direction)) {
      return false;
    }
    
    _isAnimating = true;
    notifyListeners();
    
    // Add a small delay to allow animations to be visible
    await Future.delayed(const Duration(milliseconds: 50));
    
    final oldBoard = _board;
    _board = _gameLogic.moveTiles(_board, direction);
    _lastMoveDirection = direction;
    
    // Check if the game is over or won after the move
    if (_board.won && !oldBoard.won) {
      _gamesWon++;
      _saveGameStats();
    }
    
    if (_board.gameOver && !oldBoard.gameOver) {
      _isGameActive = false;
    }
    
    _isAnimating = false;
    notifyListeners();
    return true;
  }

  /// Continue playing after winning
  void continueAfterWin() {
    if (_board.won) {
      _board = GameBoard(
        tiles: _board.tiles,
        gameOver: false,
        won: false,
        score: _board.score,
        moves: _board.moves,
      );
      notifyListeners();
    }
  }

  /// Undo the last move (if implemented with move history)
  void undoMove() {
    // This would require keeping track of previous board states
    // Not implemented in this version
  }

  /// Get a hint for the best move
  Direction? getHint() {
    return _gameLogic.getBestMove(_board);
  }

  /// Get the highest tile value on the board
  int getHighestTile() {
    return _gameLogic.getHighestTileValue(_board);
  }

  /// Load game statistics from SharedPreferences
  Future<void> _loadGameStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _gamesPlayed = prefs.getInt(_gamesPlayedKey) ?? 0;
      _gamesWon = prefs.getInt(_gamesWonKey) ?? 0;
    } catch (e) {
      debugPrint('Error loading game stats: $e');
    }
  }

  /// Save game statistics to SharedPreferences
  Future<void> _saveGameStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_gamesPlayedKey, _gamesPlayed);
      await prefs.setInt(_gamesWonKey, _gamesWon);
    } catch (e) {
      debugPrint('Error saving game stats: $e');
    }
  }

  /// Reset all game statistics
  Future<void> resetGameStats() async {
    _gamesPlayed = 0;
    _gamesWon = 0;
    await _saveGameStats();
    notifyListeners();
  }
}
