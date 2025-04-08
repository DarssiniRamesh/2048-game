import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class _GameBoardWidgetState extends State<GameBoardWidget> with SingleTickerProviderStateMixin {
  // Constants for swipe detection
  static const double _minSwipeVelocity = 300.0;
  static const double _swipeThreshold = 20.0;
  
  // Variables to track swipe gestures
  Offset? _startSwipePosition;
  Offset? _currentSwipePosition;
  Direction? _swipeDirection;
  bool _isSwipeValid = false;
  
  // Animation controller for swipe feedback
  late final AnimationController _swipeFeedbackController;
  late final Animation<double> _swipeFeedbackAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize the swipe feedback animation controller
    _swipeFeedbackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    _swipeFeedbackAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _swipeFeedbackController,
      curve: Curves.easeOut,
    ));
    
    _swipeFeedbackController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _swipeFeedbackController.reverse();
      }
    });
  }
  
  @override
  void dispose() {
    _swipeFeedbackController.dispose();
    super.dispose();
  }
  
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
      builder: (BuildContext context, BoxConstraints constraints) {
        // Calculate the size of the game board based on the available space
        final boardSize = constraints.maxWidth;
        final cellSize = (boardSize - 40) / 4; // 40 = padding (5 * 8)
        final cellPadding = 8.0;
        
        return Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) {
              if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                gameProvider.move(Direction.up);
                return KeyEventResult.handled;
              } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                gameProvider.move(Direction.down);
                return KeyEventResult.handled;
              } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                gameProvider.move(Direction.left);
                return KeyEventResult.handled;
              } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                gameProvider.move(Direction.right);
                return KeyEventResult.handled;
              }
            }
            return KeyEventResult.ignored;
          },
          child: MergeSemantics(
            child: Semantics(
              label: 'Game board',
              value: 'Current score: ${gameProvider.score}',
              hint: 'Swipe up, down, left, or right to move tiles. Use arrow keys for keyboard navigation.',
              increasedValue: 'Move up',
              decreasedValue: 'Move down',
              child: GestureDetector(
                onPanStart: (details) {
                  if (!isAnimating) {
                    _startSwipePosition = details.localPosition;
                  }
                },
                onPanUpdate: (details) {
                  if (_startSwipePosition != null && !isAnimating) {
                    setState(() {
                      _currentSwipePosition = details.localPosition;
                      
                      // Calculate swipe distance and direction
                      final dx = _currentSwipePosition!.dx - _startSwipePosition!.dx;
                      final dy = _currentSwipePosition!.dy - _startSwipePosition!.dy;
                      
                      // Determine the swipe direction based on the distance
                      if (dx.abs() > dy.abs() && dx.abs() > _swipeThreshold) {
                        // Horizontal swipe
                        _swipeDirection = dx > 0 ? Direction.right : Direction.left;
                        _isSwipeValid = true;
                      } else if (dy.abs() > dx.abs() && dy.abs() > _swipeThreshold) {
                        // Vertical swipe
                        _swipeDirection = dy > 0 ? Direction.down : Direction.up;
                        _isSwipeValid = true;
                      } else {
                        _swipeDirection = null;
                        _isSwipeValid = false;
                      }
                    });
                  }
                },
                onPanEnd: (details) async {
                  if (_startSwipePosition != null && !isAnimating) {
                    final velocity = details.velocity.pixelsPerSecond;
                    final dx = velocity.dx;
                    final dy = velocity.dy;
                    Direction? moveDirection;
                    
                    // First check if we already have a valid swipe direction from onPanUpdate
                    if (_isSwipeValid && _swipeDirection != null) {
                      moveDirection = _swipeDirection;
                    } 
                    // If not, determine direction based on velocity
                    else if (dx.abs() > dy.abs() && dx.abs() > _minSwipeVelocity) {
                      // Horizontal swipe
                      moveDirection = dx > 0 ? Direction.right : Direction.left;
                    } else if (dy.abs() > dx.abs() && dy.abs() > _minSwipeVelocity) {
                      // Vertical swipe
                      moveDirection = dy > 0 ? Direction.down : Direction.up;
                    }
                    
                    // Reset swipe tracking variables
                    setState(() {
                      _startSwipePosition = null;
                      _currentSwipePosition = null;
                      _swipeDirection = null;
                      _isSwipeValid = false;
                    });
                    
                    // Execute the move if we have a valid direction
                    if (moveDirection != null) {
                      // Check if the move is valid before applying haptic feedback
                      if (gameProvider.board.canMoveInDirection(moveDirection)) {
                        // Provide haptic feedback if enabled
                        if (settingsProvider.hapticFeedbackEnabled) {
                          HapticFeedback.mediumImpact();
                        }
                        
                        // Show swipe feedback animation
                        if (settingsProvider.animationsEnabled) {
                          _swipeFeedbackController.forward(from: 0.0);
                        }
                        
                        // Execute the move
                        await gameProvider.move(moveDirection);
                      }
                    }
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
                      ExcludeSemantics(
                        child: Stack(
                          children: _buildGridCells(context, cellSize, cellPadding),
                        ),
                      ),
                      
                      // Tiles
                      ..._buildTiles(
                        board.tiles,
                        cellSize,
                        cellPadding,
                        animationDuration
                      ),
                      
                      // Swipe direction indicator overlay
                      if (_swipeDirection != null && _isSwipeValid && settingsProvider.animationsEnabled)
                        ExcludeSemantics(
                          child: _buildSwipeIndicator(context, _swipeDirection!, boardSize),
                        ),
                      
                      // Swipe feedback animation
                      if (_swipeFeedbackAnimation.value > 0 && settingsProvider.animationsEnabled)
                        ExcludeSemantics(
                          child: _buildSwipeFeedbackOverlay(context, gameProvider.lastMoveDirection, boardSize),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds the background grid cells.
  List<Widget> _buildGridCells(BuildContext context, double cellSize, double cellPadding) {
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
  
  /// Builds a visual indicator for the current swipe direction
  Widget _buildSwipeIndicator(BuildContext context, Direction direction, double boardSize) {
    // Define arrow properties based on direction
    IconData arrowIcon;
    Alignment alignment;
    
    switch (direction) {
      case Direction.up:
        arrowIcon = Icons.keyboard_arrow_up;
        alignment = Alignment.topCenter;
        break;
      case Direction.right:
        arrowIcon = Icons.keyboard_arrow_right;
        alignment = Alignment.centerRight;
        break;
      case Direction.down:
        arrowIcon = Icons.keyboard_arrow_down;
        alignment = Alignment.bottomCenter;
        break;
      case Direction.left:
        arrowIcon = Icons.keyboard_arrow_left;
        alignment = Alignment.centerLeft;
        break;
    }
    
    return Positioned.fill(
      child: Align(
        alignment: alignment,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withAlpha(76), // 0.3 * 255 = ~76
            shape: BoxShape.circle,
          ),
          child: Icon(
            arrowIcon,
            color: Theme.of(context).colorScheme.onPrimary,
            size: 32,
          ),
        ),
      ),
    );
  }
  
  /// Builds a visual feedback overlay for a completed swipe
  Widget _buildSwipeFeedbackOverlay(BuildContext context, Direction? direction, double boardSize) {
    if (direction == null) return const SizedBox.shrink();
    
    // Create a gradient overlay based on the swipe direction
    Alignment beginAlignment;
    Alignment endAlignment;
    
    switch (direction) {
      case Direction.up:
        beginAlignment = Alignment.bottomCenter;
        endAlignment = Alignment.topCenter;
        break;
      case Direction.right:
        beginAlignment = Alignment.centerLeft;
        endAlignment = Alignment.centerRight;
        break;
      case Direction.down:
        beginAlignment = Alignment.topCenter;
        endAlignment = Alignment.bottomCenter;
        break;
      case Direction.left:
        beginAlignment = Alignment.centerRight;
        endAlignment = Alignment.centerLeft;
        break;
    }
    
    return Positioned.fill(
      child: Opacity(
        opacity: _swipeFeedbackAnimation.value * 0.3, // Fade out as animation progresses
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.0),
            gradient: LinearGradient(
              begin: beginAlignment,
              end: endAlignment,
              colors: [
                Theme.of(context).colorScheme.primary.withAlpha(0),
                Theme.of(context).colorScheme.primary.withAlpha(128), // 0.5 * 255 = 128
                Theme.of(context).colorScheme.primary.withAlpha(0),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
      ),
    );
  }

}
