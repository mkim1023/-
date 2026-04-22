import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDarkMode;
    final user = provider.currentUser;
    final myTeam = provider.currentTeamId != null
        ? provider.getTeamById(provider.currentTeamId!)
        : null;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    return Scaffold(
      appBar: AppBar(
        title: Text('프로필', style: TextStyle(fontWeight: FontWeight.w900, color: textColor)),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: primaryColor,
            ),
            onPressed: () => provider.toggleTheme(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 프로필 헤더
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1A2A1A), const Color(0xFF0F1F0F)]
                      : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? AppColors.neonGreen.withValues(alpha: 0.3) : AppColors.primaryGreen.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        user?.name[0] ?? '?',
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: primaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user?.name ?? '이름 없음',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: textColor)),
                  const SizedBox(height: 4),
                  Text(user?.phone ?? '',
                    style: TextStyle(fontSize: 14, color: subColor)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (user?.isMercenary == true) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.info.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.info, width: 1),
                          ),
                          child: Row(
                            children: [
                              const Text('🗡️ 용병', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.info)),
                              if (user?.preferredPosition != null) ...[
                                const SizedBox(width: 6),
                                PositionBadge(position: user!.preferredPosition!),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (user?.isReferee == true)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.gold, width: 1),
                          ),
                          child: Row(
                            children: [
                              const Text('🏳️ 심판', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.gold)),
                              if (user?.hasRefereeLicense == true) ...[
                                const SizedBox(width: 4),
                                const Text('🏅', style: TextStyle(fontSize: 12)),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 내 팀
            if (myTeam != null) ...[
              _SectionCard(
                title: '⚽ 내 팀',
                isDark: isDark,
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: primaryColor, width: 2),
                      ),
                      child: Center(
                        child: Text(myTeam.name[0],
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: primaryColor)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(myTeam.name,
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
                              const SizedBox(width: 8),
                              TierBadge(tier: myTeam.tier),
                            ],
                          ),
                          const SizedBox(height: 4),
                          StarProgressBar(stars: myTeam.rankStars),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${myTeam.winRate.toStringAsFixed(0)}%',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: primaryColor)),
                        Text('승률', style: TextStyle(fontSize: 11, color: subColor)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // 용병 스탯
            if (user?.isMercenary == true) ...[
              _SectionCard(
                title: '🗡️ 용병 스탯',
                isDark: isDark,
                child: Row(
                  children: [
                    Expanded(child: _StatBox(label: '평점', value: user!.mercenaryRating.toStringAsFixed(1), icon: '⭐', isDark: isDark)),
                    Expanded(child: _StatBox(label: '경기수', value: '${user.mercenaryGames}', icon: '⚽', isDark: isDark)),
                    if (user.preferredPosition != null)
                      Expanded(child: _StatBox(label: '포지션', value: user.preferredPosition!.name, icon: '📍', isDark: isDark)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // 심판 스탯
            if (user?.isReferee == true) ...[
              _SectionCard(
                title: '🏳️ 심판 스탯',
                isDark: isDark,
                child: Row(
                  children: [
                    Expanded(child: _StatBox(label: '평점', value: user!.refereeRating.toStringAsFixed(1), icon: '⭐', isDark: isDark)),
                    Expanded(child: _StatBox(label: '경기수', value: '${user.refereeGames}', icon: '📋', isDark: isDark)),
                    Expanded(child: _StatBox(label: '단가', value: '${user.refereeBasePay ~/ 10000}만원', icon: '💰', isDark: isDark)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // 테마 설정
            _SectionCard(
              title: '⚙️ 설정',
              isDark: isDark,
              child: Column(
                children: [
                  _SettingTile(
                    icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    label: isDark ? '라이트 모드로 변경' : '다크 모드로 변경',
                    trailing: Switch(
                      value: isDark,
                      onChanged: (_) => provider.toggleTheme(),
                      activeColor: primaryColor,
                    ),
                    isDark: isDark,
                  ),
                  _SettingTile(
                    icon: Icons.notifications_outlined,
                    label: '알림 설정',
                    isDark: isDark,
                  ),
                  _SettingTile(
                    icon: Icons.info_outline,
                    label: '앱 정보',
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isDark;

  const _SectionCard({required this.title, required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  final bool isDark;

  const _StatBox({required this.label, required this.value, required this.icon, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;

    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
        Text(label, style: TextStyle(fontSize: 11, color: subColor)),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final bool isDark;

  const _SettingTile({required this.icon, required this.label, this.trailing, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: subColor),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: TextStyle(fontSize: 15, color: textColor))),
          trailing ?? Icon(Icons.chevron_right, color: subColor),
        ],
      ),
    );
  }
}
