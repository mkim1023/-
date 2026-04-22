import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';
import '../mvp/mvp_screen.dart';

class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 1);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDarkMode;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    return Scaffold(
      appBar: AppBar(
        title: Text('매칭', style: TextStyle(fontWeight: FontWeight.w900, color: textColor)),
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: primaryColor),
            onPressed: () => _showCreateMatchDialog(context, provider, isDark),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
          indicatorColor: primaryColor,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(text: '매칭 모집'),
            Tab(text: '내 경기'),
            Tab(text: '랭킹'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OpenMatchesTab(provider: provider, isDark: isDark),
          _MyMatchesTab(provider: provider, isDark: isDark),
          _RankingTab(provider: provider, isDark: isDark),
        ],
      ),
    );
  }

  void _showCreateMatchDialog(BuildContext context, AppProvider provider, bool isDark) {
    MatchType selectedType = MatchType.normal;
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final textColor = isDark ? AppColors.darkText : AppColors.lightText;
          final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
          return Padding(
            padding: EdgeInsets.only(
              left: 24, right: 24, top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white24 : Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('경기 등록', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
                const SizedBox(height: 20),
                Text('경기 유형', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedType = MatchType.normal),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selectedType == MatchType.normal
                                ? (isDark ? AppColors.neonGreen : AppColors.primaryGreen)
                                : (isDark ? AppColors.darkCard : AppColors.lightBg),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text('⚽ 일반전',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: selectedType == MatchType.normal
                                    ? (isDark ? AppColors.darkBg : Colors.white) : textColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedType = MatchType.ranked),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selectedType == MatchType.ranked
                                ? AppColors.gold
                                : (isDark ? AppColors.darkCard : AppColors.lightBg),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text('🏆 랭크전',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: selectedType == MatchType.ranked ? Colors.black : textColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('경기 날짜', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (date != null) setModalState(() => selectedDate = date);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : AppColors.lightBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 18, color: subColor),
                        const SizedBox(width: 8),
                        Text(
                          '${selectedDate.year}.${selectedDate.month}.${selectedDate.day}',
                          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(hintText: '메모 (선택사항)', hintStyle: TextStyle(color: subColor)),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      provider.createMatch(
                        type: selectedType,
                        matchDate: selectedDate,
                        description: descController.text.isEmpty ? null : descController.text,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('경기가 등록되었습니다!')),
                      );
                    },
                    child: const Text('경기 등록하기'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OpenMatchesTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  const _OpenMatchesTab({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final openMatches = provider.getOpenMatches();
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    if (openMatches.isEmpty) {
      return const EmptyStateWidget(
        emoji: '⚽',
        title: '매칭 모집이 없습니다',
        subtitle: '첫 번째로 경기를 등록해보세요!',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: openMatches.length,
      itemBuilder: (context, index) {
        final match = openMatches[index];
        final hostTeam = provider.getTeamById(match.hostTeamId);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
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
                  Text('${match.matchDate.month}/${match.matchDate.day}',
                    style: TextStyle(fontSize: 12, color: subColor)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor.withValues(alpha: 0.4), width: 2),
                    ),
                    child: Center(
                      child: Text(hostTeam?.name[0] ?? 'T',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: primaryColor)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(hostTeam?.name ?? '팀',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
                            const SizedBox(width: 6),
                            if (hostTeam != null) TierBadge(tier: hostTeam.tier),
                          ],
                        ),
                        Text('${hostTeam?.region ?? ''} · ${hostTeam?.totalGames ?? 0}경기',
                          style: TextStyle(fontSize: 12, color: subColor)),
                      ],
                    ),
                  ),
                  Text('vs ???',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white30 : Colors.black26)),
                ],
              ),
              if (match.description != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBg : AppColors.lightBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(match.description!, style: TextStyle(fontSize: 13, color: subColor)),
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (provider.currentTeamId != match.hostTeamId) {
                      provider.applyForMatch(match.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('매칭 신청이 완료되었습니다!')),
                      );
                    }
                  },
                  child: Text(
                    provider.currentTeamId == match.hostTeamId ? '내 팀 경기' : '매칭 신청',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MyMatchesTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  const _MyMatchesTab({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final myMatches = provider.getMyTeamMatches();
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    if (myMatches.isEmpty) {
      return const EmptyStateWidget(emoji: '📋', title: '경기 기록이 없습니다', subtitle: '새로운 경기를 등록해보세요!');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: myMatches.length,
      itemBuilder: (context, index) {
        final match = myMatches[index];
        final hostTeam = provider.getTeamById(match.hostTeamId);
        final guestTeam = match.guestTeamId != null ? provider.getTeamById(match.guestTeamId!) : null;

        String statusText = '';
        Color statusColor = Colors.grey;
        switch (match.status) {
          case MatchStatus.pending:
            statusText = '상대팀 모집 중'; statusColor = AppColors.warning; break;
          case MatchStatus.confirmed:
            statusText = '경기 확정'; statusColor = primaryColor; break;
          case MatchStatus.waitingResult:
            statusText = '결과 확인 중'; statusColor = AppColors.info; break;
          case MatchStatus.completed:
            statusText = '경기 종료'; statusColor = subColor; break;
          default:
            statusText = '취소'; statusColor = AppColors.error;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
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
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(statusText,
                      style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  const Spacer(),
                  Text('${match.matchDate.month}/${match.matchDate.day}',
                    style: TextStyle(fontSize: 12, color: subColor)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(hostTeam?.name ?? '홈팀',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: textColor),
                          textAlign: TextAlign.center),
                        if (match.status == MatchStatus.completed && match.hostScore != null)
                          Text('${match.hostScore}',
                            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: primaryColor)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBg : AppColors.lightBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(match.status == MatchStatus.completed ? '종료' : 'VS',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: subColor)),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(guestTeam?.name ?? '모집 중',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
                            color: guestTeam != null ? textColor : subColor),
                          textAlign: TextAlign.center),
                        if (match.status == MatchStatus.completed && match.guestScore != null)
                          Text('${match.guestScore}',
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
              ),
              if (match.status == MatchStatus.confirmed) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showResultDialog(context, match, provider, isDark),
                    child: const Text('결과 입력'),
                  ),
                ),
              ],
              if (match.status == MatchStatus.completed) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => MvpScreen(matchId: match.id, isCompleted: true)),
                        ),
                        icon: const Icon(Icons.star_rounded, size: 18),
                        label: const Text('MVP 투표', style: TextStyle(fontWeight: FontWeight.w800)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showResultDialog(BuildContext context, MatchModel match, AppProvider provider, bool isDark) {
    int hostScore = 0;
    int guestScore = 0;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          title: Text('결과 입력', style: TextStyle(color: textColor, fontWeight: FontWeight.w900)),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('홈', style: TextStyle(color: textColor, fontSize: 13)),
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.remove),
                        onPressed: () => setState(() => hostScore = (hostScore - 1).clamp(0, 99))),
                      Text('$hostScore',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: textColor)),
                      IconButton(icon: const Icon(Icons.add),
                        onPressed: () => setState(() => hostScore++)),
                    ],
                  ),
                ],
              ),
              Text(' : ', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: textColor)),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('원정', style: TextStyle(color: textColor, fontSize: 13)),
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.remove),
                        onPressed: () => setState(() => guestScore = (guestScore - 1).clamp(0, 99))),
                      Text('$guestScore',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: textColor)),
                      IconButton(icon: const Icon(Icons.add),
                        onPressed: () => setState(() => guestScore++)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            ElevatedButton(
              onPressed: () {
                provider.submitMatchResult(match.id, hostScore, guestScore);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('결과가 제출되었습니다!')),
                );
              },
              child: const Text('제출'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankingTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  const _RankingTab({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final rankedTeams = provider.rankedTeams;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: rankedTeams.length,
      itemBuilder: (context, index) => TeamCard(team: rankedTeams[index], rank: index + 1),
    );
  }
}
