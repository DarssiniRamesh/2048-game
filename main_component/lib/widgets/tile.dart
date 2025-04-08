import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/tile.dart' as model;
import '../providers/settings_provider.dart';

/// A widget that represents a single tile in the 2048 game.
/// 
/// This widget renders a tile with a specific value, position, and animation state.
/// It handles the styling and animations for the tile based on its value and state.
class TileWidget extends StatefulWidget {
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
  State<TileWidget> createState() => _TileWidgetState();
}

class _TileWidgetState extends State<TileWidget> with SingleTickerProviderStateMixin {
  late AnimationController _appearController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  
  @override
  void initState() {
    super.initState();
    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _appearController,
      curve: Curves.easeOutBack,
    ));
    
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _appearController,
      curve: Curves.easeIn,
    ));
    
    // Start the animation if it's a new tile
    if (widget.tile.isNew || widget.tile.isMerged) {
      _appearController.forward(from: 0.0);
    } else {
      _appearController.value = 1.0;
    }
  }
  
  @override
  void didUpdateWidget(TileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Restart the animation if the tile has changed to a new or merged state
    if ((widget.tile.isNew && !oldWidget.tile.isNew) || 
        (widget.tile.isMerged && !oldWidget.tile.isMerged)) {
      _appearController.forward(from: 0.0);
    }
    
    // If the value changed (due to merge), play a pulse animation
    if (widget.tile.value != oldWidget.tile.value && widget.tile.isMerged) {
      _appearController.forward(from: 0.0);
    }
  }
  
  @override
  void dispose() {
    _appearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final animationsEnabled = settingsProvider.animationsEnabled;
    final animationSpeed = settingsProvider.animationSpeed;
    
    // Calculate the position of the tile on the screen
    final position = widget.tile.position;
    
    // Calculate the current offset
    final offset = Offset(
      position.column * (widget.cellSize + widget.cellPadding) + widget.cellPadding,
      position.row * (widget.cellSize + widget.cellPadding) + widget.cellPadding,
    );
    
    // Get the styling for the tile based on its value
    final tileStyle = _getTileStyle(widget.tile.value);
    
    // Calculate the animation duration based on the animation speed setting
    final effectiveDuration = animationsEnabled 
        ? Duration(milliseconds: (widget.animationDuration.inMilliseconds / animationSpeed).round())
        : Duration.zero;
    
    return AnimatedPositioned(
      duration: effectiveDuration,
      curve: Curves.easeInOut,
      left: offset.dx,
      top: offset.dy,
      child: Semantics(
        label: 'Tile ${widget.tile.value}',
        value: 'at position ${widget.tile.position.row + 1}, ${widget.tile.position.column + 1}'  
            '${widget.tile.isNew ? ', newly created' : ''}'  
            '${widget.tile.isMerged ? ', merged' : ''}',
        selected: widget.tile.isNew || widget.tile.isMerged,
        liveRegion: widget.tile.isNew || widget.tile.isMerged,
        child: AnimatedBuilder(
          animation: _appearController,
          builder: (context, child) {
            // Scale factor for new or merged tiles
            double scaleFactor = 1.0;
            if (widget.tile.isNew) {
              // New tiles grow from 0.0 to 1.0
              scaleFactor = _scaleAnimation.value;
            } else if (widget.tile.isMerged) {
              // Merged tiles pulse (grow slightly larger then back to normal)
              scaleFactor = 1.0 + (_scaleAnimation.value * 0.2); // Pulse by 20%
            }
            
            return Opacity(
              opacity: widget.tile.isNew ? _opacityAnimation.value : 1.0,
              child: Transform.scale(
                scale: animationsEnabled ? scaleFactor : 1.0,
                child: AnimatedContainer(
                  duration: effectiveDuration,
                  curve: Curves.easeInOut,
                  width: widget.cellSize,
                  height: widget.cellSize,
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
                      duration: effectiveDuration,
                      style: tileStyle.textStyle,
                      child: Text(
                        '${widget.tile.value}',
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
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
