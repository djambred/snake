import 'package:flutter/material.dart';
import '../../../../data/models/player_model.dart';
import '../../../../data/models/game_state_model.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/themes/colors.dart';
import '../../../../core/themes/text_styles.dart';
import '../../../../core/utils/game_utils.dart';
import 'player_token.dart';

class GameBoard extends StatelessWidget {
  final GameStateModel gameState;
  final Function(int)? onCellTap;

  const GameBoard({
    super.key,
    required this.gameState,
    this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellSize = (constraints.maxWidth - 40) / GameConstants.boardColumns;

        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: GridView.builder(
            reverse: true,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: GameConstants.boardColumns,
              childAspectRatio: 1,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemCount: GameConstants.boardSize,
            itemBuilder: (context, index) {
              final position = GameConstants.boardSize - index;
              return _buildCell(position, cellSize);
            },
          ),
        );
      },
    );
  }

  Widget _buildCell(int position, double size) {
    final hasSnake = GameUtils.hasSnake(position);
    final hasLadder = GameUtils.hasLadder(position);
    final isSpecial = GameUtils.isSpecialCell(position);
    final cellType = GameUtils.getSpecialCellType(position);

    Color cellColor = _getCellColor(position);
    Widget? cellIcon;
    Widget? cellDecoration;

    // Add snake/ladder indicators
    if (hasSnake) {
      final snakeEnd = GameUtils.getSnakeEnd(position);
      cellDecoration = _buildSnakeDecoration(snakeEnd!);
      cellIcon = const Icon(Icons.arrow_downward, color: Colors.white, size: 16);
    } else if (hasLadder) {
      final ladderEnd = GameUtils.getLadderEnd(position);
      cellDecoration = _buildLadderDecoration(ladderEnd!);
      cellIcon = const Icon(Icons.arrow_upward, color: Colors.white, size: 16);
    } else if (isSpecial) {
      cellIcon = _buildSpecialCellIcon(cellType, size);
    }

    // Get players at this position
    final playersHere = gameState.players
        .where((p) => p.position == position)
        .toList();

    return GestureDetector(
      onTap: () => onCellTap?.call(position),
      child: Container(
        decoration: BoxDecoration(
          color: cellColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: AppColors.boardBorder,
            width: 0.5,
          ),
        ),
        child: Stack(
          children: [
            // Background decoration
            if (cellDecoration != null) cellDecoration,

            // Position number
            Positioned(
              top: 2,
              left: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$position',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // Cell icon
            if (cellIcon != null)
              Center(child: cellIcon),

            // Players
            if (playersHere.isNotEmpty)
              Center(
                child: _buildPlayerStack(playersHere, size),
              ),

            // Win position indicator
            if (position == GameConstants.winPosition)
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.flag,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getCellColor(int position) {
    if (GameUtils.hasSnake(position)) {
      return AppColors.snakeCell;
    } else if (GameUtils.hasLadder(position)) {
      return AppColors.ladderCell;
    } else if (GameUtils.isSpecialCell(position)) {
      final cellType = GameUtils.getSpecialCellType(position);
      switch (cellType) {
        case 'infection':
          return AppColors.infectionCell;
        case 'treatment':
          return AppColors.treatmentCell;
        case 'prevention':
          return AppColors.preventionCell;
        default:
          return AppColors.normalCell;
      }
    } else if (position == GameConstants.winPosition) {
      return AppColors.accent.withOpacity(0.3);
    } else {
      // Checkerboard pattern
      final row = (position - 1) ~/ GameConstants.boardColumns;
      final col = (position - 1) % GameConstants.boardColumns;
      return (row + col) % 2 == 0
          ? AppColors.boardLight
          : AppColors.boardDark;
    }
  }

  Widget _buildSnakeDecoration(int endPosition) {
    return CustomPaint(
      painter: SnakePainter(endPosition: endPosition),
      child: Container(),
    );
  }

  Widget _buildLadderDecoration(int endPosition) {
    return CustomPaint(
      painter: LadderPainter(endPosition: endPosition),
      child: Container(),
    );
  }

  Widget? _buildSpecialCellIcon(String? cellType, double size) {
    if (cellType == null) return null;

    IconData icon;
    Color iconColor;

    switch (cellType) {
      case 'infection':
        icon = Icons.coronavirus;
        iconColor = Colors.white;
        break;
      case 'treatment':
        icon = Icons.medical_services;
        iconColor = Colors.white;
        break;
      case 'prevention':
        icon = Icons.shield;
        iconColor = Colors.white;
        break;
      default:
        return null;
    }

    return Icon(
      icon,
      color: iconColor.withOpacity(0.5),
      size: size * 0.5,
    );
  }

  Widget _buildPlayerStack(List<PlayerModel> players, double size) {
    if (players.isEmpty) return const SizedBox.shrink();

    if (players.length == 1) {
      return PlayerToken(
        player: players[0],
        size: size * 0.6,
      );
    }

    // Stack multiple players
    return SizedBox(
      width: size * 0.8,
      height: size * 0.8,
      child: Stack(
        children: players.asMap().entries.map((entry) {
          final index = entry.key;
          final player = entry.value;
          final offset = index * (size * 0.15);

          return Positioned(
            left: offset,
            top: offset,
            child: PlayerToken(
              player: player,
              size: size * 0.4,
            ),
          );
        }).toList(),
      ),
    );
  }
}

// Custom painter for snake decoration
class SnakePainter extends CustomPainter {
  final int endPosition;

  SnakePainter({required this.endPosition});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.2);
    path.quadraticBezierTo(
      size.width * 0.8,
      size.height * 0.5,
      size.width * 0.5,
      size.height * 0.8,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for ladder decoration
class LadderPainter extends CustomPainter {
  final int endPosition;

  LadderPainter({required this.endPosition});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw ladder rails
    canvas.drawLine(
      Offset(size.width * 0.3, size.height * 0.8),
      Offset(size.width * 0.3, size.height * 0.2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.7, size.height * 0.8),
      Offset(size.width * 0.7, size.height * 0.2),
      paint,
    );

    // Draw ladder rungs
    for (var i = 0; i < 3; i++) {
      final y = size.height * (0.7 - i * 0.2);
      canvas.drawLine(
        Offset(size.width * 0.3, y),
        Offset(size.width * 0.7, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}