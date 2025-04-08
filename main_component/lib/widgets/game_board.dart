import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_board.dart';
import '../models/tile.dart' as model;
import '../providers/game_provider.dart';
import '../providers/settings_provider.dart';
import 'tile.dart';

/// A widget that renders the game board grid and contains the tile widgets.
/// 
/// This widget is responsible for rendering the 4x4 grid that contains the tiles,
/// handling gesture detection for swipes, and triggering the appropriate moves
/// in the GameProvider.
class GameBoardWidget extends StatefulWidget {
  /// Creates a new game board widget.
  const GameBoardWidget({super.key});

  @override
  State<GameBoardWidget> createState() => _GameBoardWidgetState();
}

class _GameBoardWidgetState extends State<GameBoardWidget> {
  // Constants for swipe detection
  static const double _minSwipeDistance = 10.0;
  
  // Variables to track swipe gestures
  Offset? _startSwipePosition;

  @override
  Widget build(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context);
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final board = gameProvider.board;
    final isAnimating = gameProvider.isAnimating;
    // Use animation settings from the provider
    settingsProvider.animationsEnabled;
    final animationSpeed = settingsProvider.animationSpeed;
    
    // Calculate the animation duration based on the animation speed setting
    final animationDuration = Duration(
      milliseconds: (200 / animationSpeed).round(),
    );
    
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate the size of the game board based on the available space
        final boardSize = constraints.maxWidth;
        final cellSize = (boardSize - 40) / 4; // 40 = padding (5 * 8)
        final cellPadding = 8.0;
        
        return Semantics(
          label: 'Game board',
          hint: 'Swipe up, down, left, or right to move tiles',
          child: GestureDetector(
            onPanStart: (details) {
              if (!isAnimating) {
                _startSwipePosition = details.localPosition;
              }
            },
            onPanUpdate: (details) {
              // Handle swipe gestures
            },
            onPanEnd: (details) async {
              if (_startSwipePosition != null && !isAnimating) {
                final endPosition = details.velocity.pixelsPerSecond;
                final dx = endPosition.dx;
                final dy = endPosition.dy;
                
                // Determine the swipe direction based on the velocity
                if (dx.abs() > dy.abs() && dx.abs() > _minSwipeDistance) {
                  // Horizontal swipe
                  if (dx > 0) {
                    // Right swipe
                    await gameProvider.move(Direction.right);
                  } else {
                    // Left swipe
                    await gameProvider.move(Direction.left);
                  }
                } else if (dy.abs() > dx.abs() && dy.abs() > _minSwipeDistance) {
                  // Vertical swipe
                  if (dy > 0) {
                    // Down swipe
                    await gameProvider.move(Direction.down);
                  } else {
                    // Up swipe
                    await gameProvider.move(Direction.up);
                  }
                }
                
                _startSwipePosition = null;
              }
            },
            child: Container(
              width: boardSize,
              height: boardSize,
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(8.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26),
                    blurRadius: 4.0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Background grid cells
                  ..._buildGridCells(cellSize, cellPadding),
                  
                  // Tiles
                  ..._buildTiles(
                    board.tiles,
                    cellSize,
                    cellPadding,
                    animationDuration,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds the background grid cells.
  List<Widget> _buildGridCells(double cellSize, double cellPadding) {
    final cells = <Widget>[];
    
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        cells.add(
          Positioned(
            left: col * (cellSize + cellPadding) + cellPadding,
            top: row * (cellSize + cellPadding) + cellPadding,
            child: Container(
              width: cellSize,
              height: cellSize,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(89),
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
        );
      }
    }
    
    return cells;
  }

  /// Builds the tile widgets based on the current board state.
  List<Widget> _buildTiles(
    List<model.Tile> tiles,
    double cellSize,
    double cellPadding,
    Duration animationDuration,
  ) {
    return tiles.map((tile) {
      return TileWidget(
        key: ValueKey('tile_${tile.position.row}_${tile.position.column}_${tile.value}'),
        tile: tile,
        cellSize: cellSize,
        cellPadding: cellPadding,
        animationDuration: animationDuration,
      );
    }).toList();
  }
}
