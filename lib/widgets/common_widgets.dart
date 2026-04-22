import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

// 티어 배지 위젯
class TierBadge extends StatelessWidget {
  final TierType tier;
  final bool showLabel;
  final double size;

  const TierBadge({super.key, required this.tier, this.showLabel = true, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tier.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tier.color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tier.icon, style: TextStyle(fontSize: size)),
          if (showLabel) ...[
            const SizedBox(width: 4),
            Text(
              tier.name,
              style: TextStyle(
                color: tier.color,
                fontSize: size - 1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// 포지션 배지 위젯
class PositionBadge extends StatelessWidget {
  final Position position;

  const PositionBadge({super.key, required this.position});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: position.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: position.color, width: 1.5),
      ),
      child: Text(
        position.name,
        style: TextStyle(
          color: position.color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// 별 진행바 위젯
class StarProgressBar extends StatelessWidget {
  final int stars;
  final int maxStars;
  final Color? color;

  const StarProgressBar({
    super.key,
    required this.stars,
    this.maxStars = 10,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final starColor = color ?? (isDark ? AppColors.neonGreen : AppColors.primaryGreen);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxStars, (i) {
        return Icon(
          i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
          color: i < stars ? starColor : Colors.grey.withValues(alpha: 0.4),
          size: 14,
        );
      }),
    );
  }
}

// 승률 카드
class WinRateIndicator extends StatelessWidget {
  final int wins;
  final int draws;
  final int losses;

  const WinRateIndicator({
    super.key,
    required this.wins,
    required this.draws,
    required this.losses,
  });

  @override
  Widget build(BuildContext context) {
    final total = wins + draws + losses;
    final winRate = total == 0 ? 0.0 : wins / total;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${(winRate * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${wins}승 ${draws}무 ${losses}패',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: winRate,
            backgroundColor: isDark ? AppColors.darkCard : const Color(0xFFEEEEEE),
            valueColor: AlwaysStoppedAnimation(
              isDark ? AppColors.neonGreen : AppColors.primaryGreen,
            ),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}

// 경기 타입 배지
class MatchTypeBadge extends StatelessWidget {
  final MatchType type;

  const MatchTypeBadge({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final isRanked = type == MatchType.ranked;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: isRanked
            ? const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFF8C00)])
            : const LinearGradient(colors: [Color(0xFF3399FF), Color(0xFF0066CC)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isRanked ? '🏆 랭크전' : '⚽ 일반전',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// 팀 카드
class TeamCard extends StatelessWidget {
  final TeamModel team;
  final int? rank;
  final VoidCallback? onTap;

  const TeamCard({super.key, required this.team, this.rank, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: isDark
              ? Border.all(color: Colors.white.withValues(alpha: 0.05))
              : Border.all(color: Colors.grey.withValues(alpha: 0.15)),
          boxShadow: isDark
              ? []
              : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            if (rank != null) ...[
              SizedBox(
                width: 32,
                child: Text(
                  '#$rank',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: rank! <= 3 ? AppColors.gold : subColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.lightBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.neonGreen.withValues(alpha: 0.3) : AppColors.primaryGreen.withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  team.name.isNotEmpty ? team.name[0] : 'T',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          team.name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      TierBadge(tier: team.tier),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 12, color: subColor),
                      const SizedBox(width: 2),
                      Text(team.region, style: TextStyle(fontSize: 12, color: subColor)),
                      const SizedBox(width: 8),
                      Icon(Icons.people, size: 12, color: subColor),
                      const SizedBox(width: 2),
                      Text('${team.memberIds.length}명', style: TextStyle(fontSize: 12, color: subColor)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      StarProgressBar(stars: team.rankStars),
                      const SizedBox(width: 8),
                      Text(
                        '${team.rankStars}/10',
                        style: TextStyle(fontSize: 11, color: subColor),
                      ),
                      const Spacer(),
                      Text(
                        '${team.winRate.toStringAsFixed(0)}% 승률',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 섹션 헤더
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.actionText, this.onAction});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        const Spacer(),
        if (actionText != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionText!,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

// 빈 상태 위젯
class EmptyStateWidget extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final String? buttonText;
  final VoidCallback? onButton;

  const EmptyStateWidget({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    this.buttonText,
    this.onButton,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
            ),
            textAlign: TextAlign.center,
          ),
          if (buttonText != null) ...[
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onButton,
              child: Text(buttonText!),
            ),
          ],
        ],
      ),
    );
  }
}
