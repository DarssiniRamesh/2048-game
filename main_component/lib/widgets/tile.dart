import 'package:flutter/material.dart';
import '../models/tile.dart' as model;

/// A widget that represents a single tile in the 2048 game.
/// 
/// This widget renders a tile with a specific value, position, and animation state.
/// It handles the styling and animations for the tile based on its value and state.
class TileWidget extends StatelessWidget {
  /// The tile model containing the value, position, and state information.
  final model.Tile tile;
  
  /// The size of each cell in the game board grid.
  final double cellSize;
  
  /// The spacing between cells in the game board grid.
  final double cellPadding;
  
  /// The duration for tile animations.
  final Duration animationDuration;

  /// Creates a new tile widget.
  const TileWidget({
    super.key,
    required this.tile,
    required this.cellSize,
    this.cellPadding = 8.0,
    this.animationDuration = const Duration(milliseconds: 200),
  });

  @override
  Widget build(BuildContext context) {
    // Calculate the position of the tile on the screen
    final position = tile.position;
    final offset = Offset(
      position.column * (cellSize + cellPadding) + cellPadding,
      position.row * (cellSize + cellPadding) + cellPadding,
    );
    
    // Get the styling for the tile based on its value
    final tileStyle = _getTileStyle(tile.value);
    
    return AnimatedPositioned(
      duration: animationDuration,
      curve: Curves.easeInOut,
      left: offset.dx,
      top: offset.dy,
      child: Semantics(
        label: 'Tile with value ${tile.value}',
        child: AnimatedContainer(
          duration: animationDuration,
          curve: Curves.easeInOut,
          width: cellSize,
          height: cellSize,
          decoration: BoxDecoration(
            color: tileStyle.backgroundColor,
            borderRadius: BorderRadius.circular(8.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(26),
                blurRadius: 2.0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: animationDuration,
              style: tileStyle.textStyle,
              child: Text(
                '${tile.value}',
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Returns the style for a tile based on its value.
  _TileStyle _getTileStyle(int value) {
    switch (value) {
      case 2:
        return _TileStyle(
          backgroundColor: const Color(0xFFEEE4DA),
          textStyle: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF776E65),
          ),
        );
      case 4:
        return _TileStyle(
          backgroundColor: const Color(0xFFEDE0C8),
          textStyle: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF776E65),
          ),
        );
      case 8:
        return _TileStyle(
          backgroundColor: const Color(0xFFF2B179),
          textStyle: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      case 16:
        return _TileStyle(
          backgroundColor: const Color(0xFFF59563),
          textStyle: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      case 32:
        return _TileStyle(
          backgroundColor: const Color(0xFFF67C5F),
          textStyle: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      case 64:
        return _TileStyle(
          backgroundColor: const Color(0xFFF65E3B),
          textStyle: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      case 128:
        return _TileStyle(
          backgroundColor: const Color(0xFFEDCF72),
          textStyle: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      case 256:
        return _TileStyle(
          backgroundColor: const Color(0xFFEDCC61),
          textStyle: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      case 512:
        return _TileStyle(
          backgroundColor: const Color(0xFFEDC850),
          textStyle: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      case 1024:
        return _TileStyle(
          backgroundColor: const Color(0xFFEDC53F),
          textStyle: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      case 2048:
        return _TileStyle(
          backgroundColor: const Color(0xFFEDC22E),
          textStyle: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
      default:
        // For values higher than 2048
        return _TileStyle(
          backgroundColor: const Color(0xFF3C3A32),
          textStyle: TextStyle(
            fontSize: value >= 10000 ? 18 : 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        );
    }
  }
}

/// Helper class to store the style information for a tile.
class _TileStyle {
  final Color backgroundColor;
  final TextStyle textStyle;

  const _TileStyle({
    required this.backgroundColor,
    required this.textStyle,
  });
}
