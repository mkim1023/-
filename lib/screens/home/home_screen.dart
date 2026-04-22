import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';
import '../mvp/mvp_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDarkMode;
    final myTeam = provider.currentTeamId != null
        ? provider.getTeamById(provider.currentTeamId!)
        : null;
    final rankedTeams = provider.rankedTeams;
    final openMatches = provider.getOpenMatches();
    final myMatches = provider.getMyTeamMatches();
    final completedMatches = myMatches.where((m) => m.status == MatchStatus.completed).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // 앱바
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'THE',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: isDark ? AppColors.darkText : AppColors.lightText,
                                letterSpacing: 1,
                              ),
                            ),
                            Text(
                              ' TEN',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '⚽ 축구 팀 매칭 플랫폼',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => provider.toggleTheme(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : AppColors.lightCard,
                          shape: BoxShape.circle,
                          boxShadow: isDark ? [] : [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8),
                          ],
                        ),
                        child: Icon(
                          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                          color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_outlined,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 내 팀 카드
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: myTeam != null
                    ? _MyTeamCard(team: myTeam, isDark: isDark)
                    : _NoTeamCard(isDark: isDark),
              ),
            ),

            // 빠른 메뉴
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: '빠른 메뉴'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _QuickMenuButton(
                          icon: Icons.sports_soccer,
                          label: '매칭 등록',
                          color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                          isDark: isDark,
                          onTap: () {},
                        ),
                        const SizedBox(width: 10),
                        _QuickMenuButton(
                          icon: Icons.emoji_events,
                          label: '랭킹',
                          color: AppColors.gold,
                          isDark: isDark,
                          onTap: () {},
                        ),
                        const SizedBox(width: 10),
                        _QuickMenuButton(
                          icon: Icons.person_search,
                          label: '용병 구하기',
                          color: AppColors.info,
                          isDark: isDark,
                          onTap: () {},
                        ),
                        const SizedBox(width: 10),
                        _QuickMenuButton(
                          icon: Icons.stadium,
                          label: '경기장',
                          color: AppColors.warning,
                          isDark: isDark,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 최근 경기 & MVP
            if (completedMatches.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: SectionHeader(title: '🌟 최근 경기 & MVP'),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= completedMatches.take(3).length) return null;
                    final match = completedMatches[index];
                    final hostTeam = provider.getTeamById(match.hostTeamId);
                    final guestTeam = match.guestTeamId != null ? provider.getTeamById(match.guestTeamId!) : null;
                    final mvp = provider.getMvpByMatch(match.id);
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: _CompletedMatchCard(
                        match: match,
                        hostTeam: hostTeam,
                        guestTeam: guestTeam,
                        mvp: mvp,
                        isDark: isDark,
                        onMvpTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => MvpScreen(matchId: match.id, isCompleted: true)),
                        ),
                      ),
                    );
                  },
                  childCount: completedMatches.take(3).length,
                ),
              ),
            ],

            // 팀 랭킹 TOP5
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: SectionHeader(
                  title: '🏆 팀 랭킹 TOP 5',
                  actionText: '전체보기',
                  onAction: () {},
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= rankedTeams.take(5).length) return null;
                  final team = rankedTeams[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: TeamCard(team: team, rank: index + 1),
                  );
                },
                childCount: rankedTeams.take(5).length,
              ),
            ),

            // 매칭 모집
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: SectionHeader(
                  title: '📣 매칭 모집 중',
                  actionText: '전체보기',
                  onAction: () {},
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= openMatches.take(3).length) return null;
                  final match = openMatches[index];
                  final hostTeam = provider.getTeamById(match.hostTeamId);
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: _MatchOpenCard(match: match, team: hostTeam, isDark: isDark),
                  );
                },
                childCount: openMatches.take(3).length,
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}

class _MyTeamCard extends StatelessWidget {
  final TeamModel team;
  final bool isDark;

  const _MyTeamCard({required this.team, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A2A1A), const Color(0xFF0F1F0F)]
              : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.neonGreen.withValues(alpha: 0.3) : AppColors.primaryGreen.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    team.name[0],
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          team.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                          ),
                        ),
                        const SizedBox(width: 8),
                        TierBadge(tier: team.tier),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${team.region} · ${team.memberIds.length}명',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${team.wins}',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                      ),
                    ),
                    Text('승', style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub)),
                  ],
                ),
              ),
              Container(height: 30, width: 1, color: isDark ? Colors.white12 : Colors.black12),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${team.draws}',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: isDark ? AppColors.darkText : AppColors.lightText),
                    ),
                    Text('무', style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub)),
                  ],
                ),
              ),
              Container(height: 30, width: 1, color: isDark ? Colors.white12 : Colors.black12),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${team.losses}',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.error),
                    ),
                    Text('패', style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub)),
                  ],
                ),
              ),
              Container(height: 30, width: 1, color: isDark ? Colors.white12 : Colors.black12),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '${team.winRate.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                      ),
                    ),
                    Text('승률', style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.star_rounded, size: 16, color: isDark ? AppColors.neonGreen : AppColors.primaryGreen),
              const SizedBox(width: 4),
              Text(
                '랭크 별 ${team.rankStars}/10',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
              const Spacer(),
              StarProgressBar(stars: team.rankStars),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoTeamCard extends StatelessWidget {
  final bool isDark;
  const _NoTeamCard({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black12,
        ),
      ),
      child: Column(
        children: [
          const Text('⚽', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(
            '팀이 없습니다',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: () {}, child: const Text('팀 만들기 / 팀 찾기')),
        ],
      ),
    );
  }
}

class _QuickMenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _QuickMenuButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchOpenCard extends StatelessWidget {
  final MatchModel match;
  final TeamModel? team;
  final bool isDark;

  const _MatchOpenCard({required this.match, this.team, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MatchTypeBadge(type: match.type),
              const Spacer(),
              Text(
                '${match.matchDate.month}/${match.matchDate.day} ${match.matchDate.hour}:00',
                style: TextStyle(fontSize: 12, color: subColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightBg,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    team?.name[0] ?? 'T',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team?.name ?? '팀',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor),
                    ),
                    if (match.description != null)
                      Text(match.description!, style: TextStyle(fontSize: 12, color: subColor)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  minimumSize: Size.zero,
                ),
                child: const Text('신청하기', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// 완료된 경기 카드 (홈화면용)
class _CompletedMatchCard extends StatelessWidget {
  final MatchModel match;
  final TeamModel? hostTeam;
  final TeamModel? guestTeam;
  final MvpRecord? mvp;
  final bool isDark;
  final VoidCallback onMvpTap;

  const _CompletedMatchCard({
    required this.match,
    this.hostTeam,
    this.guestTeam,
    this.mvp,
    required this.isDark,
    required this.onMvpTap,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              MatchTypeBadge(type: match.type),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: subColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('종료', style: TextStyle(fontSize: 11, color: subColor, fontWeight: FontWeight.w700)),
              ),
              const Spacer(),
              Text(
                '${match.matchDate.month}/${match.matchDate.day}',
                style: TextStyle(fontSize: 12, color: subColor),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  hostTeam?.name ?? '홈팀',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textColor),
                  textAlign: TextAlign.center,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBg : AppColors.lightBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${match.hostScore} : ${match.guestScore}',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: textColor),
                ),
              ),
              Expanded(
                child: Text(
                  guestTeam?.name ?? '원정팀',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textColor),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          // MVP 표시
          if (mvp != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🌟 MVP ', style: TextStyle(fontSize: 13, color: AppColors.gold, fontWeight: FontWeight.w700)),
                  Text(mvp!.playerName, style: const TextStyle(fontSize: 14, color: AppColors.gold, fontWeight: FontWeight.w900)),
                  Text(' (${mvp!.teamName})', style: TextStyle(fontSize: 12, color: subColor)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onMvpTap,
              icon: const Icon(Icons.star_rounded, size: 16),
              label: Text(
                mvp != null ? 'MVP 카드 보기 📸' : 'MVP 투표하기 🌟',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
