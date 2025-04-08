import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_board.dart';
import '../providers/game_provider.dart';
import '../providers/score_provider.dart';
import '../widgets/game_board.dart';
import 'settings_screen.dart';

/// The main game screen that includes the game board, score display, and game controls.
class GameScreen extends StatelessWidget {
  /// Creates a new game screen.
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final scoreProvider = Provider.of<ScoreProvider>(context);
    
    // Check for game over or win conditions
    _checkGameStatus(context, gameProvider, scoreProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('2048'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            _buildScoreSection(context, scoreProvider),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 500, // Maximum width for the game board
                  ),
                  child: const GameBoardWidget(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildControlButtons(context, gameProvider),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Builds the score section displaying current and best scores.
  Widget _buildScoreSection(BuildContext context, ScoreProvider scoreProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildScoreBox(
            context,
            'Score',
            '${scoreProvider.currentScore}',
          ),
          _buildScoreBox(
            context,
            'Best',
            '${scoreProvider.bestScore}',
          ),
        ],
      ),
    );
  }

  /// Builds a score box with a label and value.
  Widget _buildScoreBox(BuildContext context, String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8.0),
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(26),
              blurRadius: 2.0,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the control buttons for the game.
  Widget _buildControlButtons(BuildContext context, GameProvider gameProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => gameProvider.newGame(),
              icon: const Icon(Icons.refresh),
              label: const Text('New Game'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // Get a hint for the best move
                final bestMove = gameProvider.getHint();
                if (bestMove != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Hint: Swipe ${_directionToString(bestMove)}'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.lightbulb_outline),
              label: const Text('Hint'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                foregroundColor: Theme.of(context).colorScheme.onSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Converts a Direction enum to a user-friendly string.
  String _directionToString(Direction direction) {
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

  /// Checks for game over or win conditions and shows appropriate dialogs.
  void _checkGameStatus(BuildContext context, GameProvider gameProvider, ScoreProvider scoreProvider) {
    // Only check if there's a condition to show dialog
    if (!gameProvider.hasWon && !gameProvider.isGameOver) return;
    
    // Use Future.delayed to avoid showing dialog during build
    Future.delayed(Duration.zero, () {
      // Verify the context is still valid and mounted
      if (!context.mounted) return;
      
      if (gameProvider.hasWon && gameProvider.isGameActive) {
        _showGameWonDialog(context, gameProvider, scoreProvider);
      } else if (gameProvider.isGameOver && !gameProvider.isGameActive) {
        _showGameOverDialog(context, gameProvider, scoreProvider);
      }
    });
  }

  /// Shows a dialog when the player wins the game.
  void _showGameWonDialog(BuildContext context, GameProvider gameProvider, ScoreProvider scoreProvider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('You Win!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Congratulations! You reached 2048!'),
            const SizedBox(height: 16),
            Text('Score: ${scoreProvider.currentScore}'),
            const SizedBox(height: 8),
            Text('Highest Tile: ${gameProvider.getHighestTile()}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              gameProvider.continueAfterWin();
            },
            child: const Text('Continue Playing'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Add the score to history before starting a new game
              scoreProvider.addScoreToHistory(
                scoreProvider.currentScore,
                gameProvider.getHighestTile(),
              );
              gameProvider.newGame();
              scoreProvider.resetCurrentScore();
            },
            child: const Text('New Game'),
          ),
        ],
      ),
    );
  }

  /// Shows a dialog when the game is over.
  void _showGameOverDialog(BuildContext context, GameProvider gameProvider, ScoreProvider scoreProvider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Game Over'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No more moves available!'),
            const SizedBox(height: 16),
            Text('Score: ${scoreProvider.currentScore}'),
            const SizedBox(height: 8),
            Text('Highest Tile: ${gameProvider.getHighestTile()}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Add the score to history before starting a new game
              scoreProvider.addScoreToHistory(
                scoreProvider.currentScore,
                gameProvider.getHighestTile(),
              );
              gameProvider.newGame();
              scoreProvider.resetCurrentScore();
            },
            child: const Text('New Game'),
          ),
        ],
      ),
    );
  }
}
