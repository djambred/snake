import 'package:flutter/material.dart';
import '../../../../data/models/player_model.dart';
import '../../../../core/themes/colors.dart';
import '../../../../core/themes/text_styles.dart';
import '../../../../core/utils/helpers.dart';

class PlayerToken extends StatelessWidget {
  final PlayerModel player;
  final double size;
  final bool showName;
  final bool showHealth;
  final bool isCurrentPlayer;
  final VoidCallback? onTap;

  const PlayerToken({
    super.key,
    required this.player,
    this.size = 40,
    this.showName = false,
    this.showHealth = false,
    this.isCurrentPlayer = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final playerColor = AppColors.getPlayerColor(player.playerIndex);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Glow effect for current player
              if (isCurrentPlayer)
                Container(
                  width: size + 8,
                  height: size + 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: playerColor.withOpacity(0.6),
                        blurRadius: 12,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              // Token container
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: playerColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: player.avatarUrl != null
                      ? ClipOval(
                          child: Image.network(
                            player.avatarUrl!,
                            width: size - 6,
                            height: size - 6,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildInitials();
                            },
                          ),
                        )
                      : _buildInitials(),
                ),
              ),
              // AI indicator
              if (player.isAI)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.smart_toy,
                      size: size * 0.3,
                      color: Colors.white,
                    ),
                  ),
                ),
              // Online indicator
              if (!player.isAI)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: size * 0.25,
                    height: size * 0.25,
                    decoration: BoxDecoration(
                      color: player.isOnline
                          ? AppColors.success
                          : AppColors.textSecondary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (showName) ...[
            const SizedBox(height: 4),
            Text(
              player.name,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: isCurrentPlayer
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (showHealth) ...[
            const SizedBox(height: 2),
            _buildHealthIndicator(),
          ],
        ],
      ),
    );
  }

  Widget _buildInitials() {
    return Text(
      Helpers.getInitials(player.name),
      style: TextStyle(
        fontSize: size * 0.4,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildHealthIndicator() {
    final healthColor = AppColors.getHealthColor(player.health);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.favorite,
          size: 12,
          color: healthColor,
        ),
        const SizedBox(width: 2),
        Text(
          '${player.health}',
          style: AppTextStyles.caption.copyWith(
            color: healthColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// Animated Player Token (for movement)
class AnimatedPlayerToken extends StatefulWidget {
  final PlayerModel player;
  final Offset position;
  final double size;
  final Duration duration;
  final Curve curve;

  const AnimatedPlayerToken({
    super.key,
    required this.player,
    required this.position,
    this.size = 40,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeInOut,
  });

  @override
  State<AnimatedPlayerToken> createState() => _AnimatedPlayerTokenState();
}

class _AnimatedPlayerTokenState extends State<AnimatedPlayerToken>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _positionAnimation;
  Offset? _previousPosition;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _previousPosition = widget.position;
    _positionAnimation = Tween<Offset>(
      begin: widget.position,
      end: widget.position,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    ));
  }

  @override
  void didUpdateWidget(AnimatedPlayerToken oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.position != widget.position) {
      _previousPosition = oldWidget.position;
      _positionAnimation = Tween<Offset>(
        begin: _previousPosition,
        end: widget.position,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: widget.curve,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _positionAnimation,
      builder: (context, child) {
        return Positioned(
          left: _positionAnimation.value.dx,
          top: _positionAnimation.value.dy,
          child: PlayerToken(
            player: widget.player,
            size: widget.size,
          ),
        );
      },
    );
  }
}

// Player Info Card
class PlayerInfoCard extends StatelessWidget {
  final PlayerModel player;
  final bool isCurrentPlayer;

  const PlayerInfoCard({
    super.key,
    required this.player,
    this.isCurrentPlayer = false,
  });

  @override
  Widget build(BuildContext context) {
    final playerColor = AppColors.getPlayerColor(player.playerIndex);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrentPlayer
            ? playerColor.withOpacity(0.1)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentPlayer ? playerColor : AppColors.border,
          width: isCurrentPlayer ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          PlayerToken(
            player: player,
            size: 48,
            isCurrentPlayer: isCurrentPlayer,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildStat(
                      Icons.location_on,
                      'Pos: ${player.position}',
                    ),
                    const SizedBox(width: 12),
                    _buildStat(
                      Icons.star,
                      'Score: ${player.score}',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 8,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: player.healthPercentage,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.getHealthColor(player.health),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}