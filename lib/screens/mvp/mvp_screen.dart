import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';

class MvpScreen extends StatefulWidget {
  final String matchId;
  final bool isCompleted;

  const MvpScreen({super.key, required this.matchId, this.isCompleted = false});

  @override
  State<MvpScreen> createState() => _MvpScreenState();
}

class _MvpScreenState extends State<MvpScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    final match = provider.matches.firstWhere((m) => m.id == widget.matchId);
    final hostTeam = provider.getTeamById(match.hostTeamId);
    final guestTeam = match.guestTeamId != null ? provider.getTeamById(match.guestTeamId!) : null;
    final mvp = provider.getMvpByMatch(widget.matchId);
    final hasVoted = provider.hasVotedMvp(widget.matchId);
    final voteCount = provider.getMvpVoteCount(widget.matchId);
    final players = provider.getMatchPlayers(widget.matchId);

    return Scaffold(
      appBar: AppBar(
        title: Text('MVP 투표', style: TextStyle(fontWeight: FontWeight.w900, color: textColor)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
          indicatorColor: primaryColor,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(text: '🌟 MVP 투표'),
            Tab(text: '📊 선수 기록'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MvpVoteTab(
            provider: provider,
            isDark: isDark,
            matchId: widget.matchId,
            match: match,
            hostTeam: hostTeam,
            guestTeam: guestTeam,
            mvp: mvp,
            hasVoted: hasVoted,
            voteCount: voteCount,
            players: players,
          ),
          _PlayerRecordTab(
            provider: provider,
            isDark: isDark,
            matchId: widget.matchId,
            players: players,
            hostTeam: hostTeam,
            guestTeam: guestTeam,
          ),
        ],
      ),
    );
  }
}

class _MvpVoteTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  final String matchId;
  final MatchModel match;
  final TeamModel? hostTeam;
  final TeamModel? guestTeam;
  final MvpRecord? mvp;
  final bool hasVoted;
  final Map<String, int> voteCount;
  final List<PlayerMatchRecord> players;

  const _MvpVoteTab({
    required this.provider,
    required this.isDark,
    required this.matchId,
    required this.match,
    required this.hostTeam,
    required this.guestTeam,
    required this.mvp,
    required this.hasVoted,
    required this.voteCount,
    required this.players,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 경기 결과 헤더
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1A2A1A), const Color(0xFF0A1A0A)]
                    : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Text('⚽ 경기 결과', style: TextStyle(fontSize: 13, color: subColor)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(hostTeam?.name ?? '홈팀',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: textColor),
                        textAlign: TextAlign.center),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkBg : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${match.hostScore ?? 0} : ${match.guestScore ?? 0}',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: textColor),
                      ),
                    ),
                    Expanded(
                      child: Text(guestTeam?.name ?? '원정팀',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: textColor),
                        textAlign: TextAlign.center),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // MVP 확정됐으면 보여주기
          if (mvp != null) ...[
            _MvpResultCard(mvp: mvp!, isDark: isDark, onShare: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MvpShareCard(mvp: mvp!, isDark: isDark),
                ),
              );
            }),
            const SizedBox(height: 20),
          ],

          // 투표 섹션
          if (mvp == null) ...[
            Text('🌟 MVP 투표', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
            const SizedBox(height: 4),
            Text(
              hasVoted ? '✅ 투표 완료! 결과를 기다려주세요.' : '상대팀 선수에게 투표하세요 (자기팀 선수 투표 불가)',
              style: TextStyle(fontSize: 13, color: subColor),
            ),
            const SizedBox(height: 12),

            if (players.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text('선수 기록 탭에서 선수를 먼저 추가해주세요!',
                      style: TextStyle(color: subColor), textAlign: TextAlign.center),
                  ],
                ),
              )
            else
              ...players.map((player) {
                final isMyTeam = player.teamId == provider.currentTeamId;
                final votes = voteCount[player.playerId] ?? 0;
                final team = player.teamId == match.hostTeamId ? hostTeam : guestTeam;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isMyTeam
                          ? Colors.transparent
                          : (hasVoted ? Colors.transparent : primaryColor.withValues(alpha: 0.3)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(player.playerName[0],
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: primaryColor)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(player.playerName,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
                            Text(team?.name ?? '',
                              style: TextStyle(fontSize: 12, color: subColor)),
                            if (player.goals > 0 || player.assists > 0)
                              Text('⚽${player.goals}골 🎯${player.assists}도움',
                                style: TextStyle(fontSize: 12, color: primaryColor, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      if (hasVoted)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('$votes표',
                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
                        )
                      else if (!isMyTeam)
                        ElevatedButton(
                          onPressed: () {
                            final success = provider.voteMvp(matchId, player.playerId);
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${player.playerName} 선수에게 투표했습니다! 🌟')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                          child: const Text('투표', style: TextStyle(fontSize: 13)),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.lightBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('내 팀', style: TextStyle(color: subColor, fontSize: 12)),
                        ),
                    ],
                  ),
                );
              }),

            if (hasVoted && mvp == null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    provider.finalizeMvp(matchId);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('MVP가 확정되었습니다! 🌟')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('MVP 확정하기 🏆', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _MvpResultCard extends StatelessWidget {
  final MvpRecord mvp;
  final bool isDark;
  final VoidCallback onShare;

  const _MvpResultCard({required this.mvp, required this.isDark, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFF9B59B6), Color(0xFF4A00A0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD700).withValues(alpha: 0.4),
            blurRadius: 20, spreadRadius: 2, offset: const Offset(0, 0)),
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.5),
            blurRadius: 30, spreadRadius: 5, offset: const Offset(0, 8)),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1E0A4A), Color(0xFF0D0A2E), Color(0xFF080818)],
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF4A00A0)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.6), width: 1.5),
                boxShadow: [BoxShadow(color: const Color(0xFF7C3AED).withValues(alpha: 0.5), blurRadius: 10)],
              ),
              child: const Text('⭐ 이 경기의 MVP ⭐',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFFFFD700))),
            ),
            const SizedBox(height: 8),
            // 스마일 캐릭터
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 110, height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      const Color(0xFFFFD700).withValues(alpha: 0.4),
                      const Color(0xFF7C3AED).withValues(alpha: 0.2),
                      Colors.transparent,
                    ]),
                  ),
                ),
                Image.asset(
                  'assets/images/mvp_smile_character.png',
                  width: 100, height: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => Image.network(
                    'https://www.genspark.ai/api/files/s/3qxVqyTd?cache_control=3600',
                    width: 100, height: 100, fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Text('😄', style: TextStyle(fontSize: 60)),
                  ),
                ),
                const Positioned(
                  right: 0, bottom: 0,
                  child: Text('🏆', style: TextStyle(fontSize: 22)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFFFFF), Color(0xFFFFD700)],
                stops: [0.0, 0.5, 1.0],
              ).createShader(bounds),
              child: Text(mvp.playerName,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
            ),
            const SizedBox(height: 2),
            Text(mvp.teamName,
              style: const TextStyle(fontSize: 14, color: Color(0xFFB39DDB), fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF3E1A00),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('${mvp.voteCount}표 획득',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFFFFD700))),
            ),
            const SizedBox(height: 14),
            const Text('🎊 🎉 🎊', style: TextStyle(fontSize: 20, letterSpacing: 6)),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onShare,
                icon: const Icon(Icons.camera_alt_rounded),
                label: const Text('인스타에 자랑하기 📸', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE040FB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 6,
                  shadowColor: const Color(0xFFE040FB).withValues(alpha: 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerRecordTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  final String matchId;
  final List<PlayerMatchRecord> players;
  final TeamModel? hostTeam;
  final TeamModel? guestTeam;

  const _PlayerRecordTab({
    required this.provider,
    required this.isDark,
    required this.matchId,
    required this.players,
    required this.hostTeam,
    required this.guestTeam,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    return Column(
      children: [
        Expanded(
          child: players.isEmpty
              ? EmptyStateWidget(
                  emoji: '📊',
                  title: '선수 기록이 없습니다',
                  subtitle: '선수를 추가해주세요',
                  buttonText: '선수 추가',
                  onButton: () => _showAddPlayerDialog(context),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: players.length,
                  itemBuilder: (context, index) {
                    final player = players[index];
                    final team = player.teamId == hostTeam?.id ? hostTeam : guestTeam;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: primaryColor.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(player.playerName[0],
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: primaryColor)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(player.playerName,
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
                                Text(team?.name ?? '', style: TextStyle(fontSize: 12, color: subColor)),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              _StatChip(label: '⚽', value: '${player.goals}', isDark: isDark),
                              const SizedBox(width: 6),
                              _StatChip(label: '🎯', value: '${player.assists}', isDark: isDark),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => _showAddPlayerDialog(context),
              icon: const Icon(Icons.person_add),
              label: const Text('선수 추가하기'),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddPlayerDialog(BuildContext context) {
    final nameController = TextEditingController();
    String selectedTeamId = hostTeam?.id ?? '';
    int goals = 0;
    int assists = 0;
    final isDarkMode = provider.isDarkMode;
    final textColor = isDarkMode ? AppColors.darkText : AppColors.lightText;
    final subColor = isDarkMode ? AppColors.darkTextSub : AppColors.lightTextSub;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: isDarkMode ? Colors.white24 : Colors.black26, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 20),
              Text('선수 추가', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(hintText: '선수 이름', hintStyle: TextStyle(color: subColor)),
              ),
              const SizedBox(height: 16),
              Text('소속 팀', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (hostTeam != null)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedTeamId = hostTeam!.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selectedTeamId == hostTeam!.id
                                ? (isDarkMode ? AppColors.neonGreen : AppColors.primaryGreen)
                                : (isDarkMode ? AppColors.darkCard : AppColors.lightBg),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(hostTeam!.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: selectedTeamId == hostTeam!.id
                                    ? (isDarkMode ? AppColors.darkBg : Colors.white)
                                    : textColor,
                              )),
                          ),
                        ),
                      ),
                    ),
                  if (hostTeam != null && guestTeam != null) const SizedBox(width: 10),
                  if (guestTeam != null)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedTeamId = guestTeam!.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selectedTeamId == guestTeam!.id
                                ? (isDarkMode ? AppColors.neonGreen : AppColors.primaryGreen)
                                : (isDarkMode ? AppColors.darkCard : AppColors.lightBg),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(guestTeam!.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: selectedTeamId == guestTeam!.id
                                    ? (isDarkMode ? AppColors.darkBg : Colors.white)
                                    : textColor,
                              )),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('⚽ 골', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                        Row(
                          children: [
                            IconButton(icon: const Icon(Icons.remove),
                              onPressed: () => setModalState(() => goals = (goals - 1).clamp(0, 20))),
                            Text('$goals', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
                            IconButton(icon: const Icon(Icons.add),
                              onPressed: () => setModalState(() => goals++)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('🎯 도움', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                        Row(
                          children: [
                            IconButton(icon: const Icon(Icons.remove),
                              onPressed: () => setModalState(() => assists = (assists - 1).clamp(0, 20))),
                            Text('$assists', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
                            IconButton(icon: const Icon(Icons.add),
                              onPressed: () => setModalState(() => assists++)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isEmpty) return;
                    provider.registerPlayerRecord(
                      matchId,
                      'player_${DateTime.now().millisecondsSinceEpoch}',
                      nameController.text,
                      selectedTeamId,
                      goals: goals,
                      assists: assists,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('선수 추가'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _StatChip({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$label $value',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: isDark ? AppColors.darkText : AppColors.lightText,
        )),
    );
  }
}

// ===== 공유 카드 화면들 =====

// 플랩풋볼 MOM 스타일 MVP 공유 카드
class MvpShareCard extends StatefulWidget {
  final MvpRecord mvp;
  final bool isDark;

  const MvpShareCard({super.key, required this.mvp, required this.isDark});

  @override
  State<MvpShareCard> createState() => _MvpShareCardState();
}

class _MvpShareCardState extends State<MvpShareCard> with TickerProviderStateMixin {
  late AnimationController _starController;
  late AnimationController _scaleController;
  late AnimationController _confettiController;
  late Animation<double> _scaleAnim;
  late Animation<double> _starAnim;

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _scaleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _confettiController = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _starAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _starController, curve: Curves.easeInOut),
    );
    _scaleController.forward();
  }

  @override
  void dispose() {
    _starController.dispose();
    _scaleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D2A),
        elevation: 0,
        title: const Text('MVP 카드 🏆', style: TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.w900, letterSpacing: 1)),
        iconTheme: const IconThemeData(color: Color(0xFFFFD700)),
        actions: [
          TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Row(children: [
                    Icon(Icons.check_circle, color: Colors.white),
                    SizedBox(width: 8),
                    Text('저장 완료! 인스타에 자랑하세요 📸', style: TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                  backgroundColor: const Color(0xFF4CAF50),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            icon: const Icon(Icons.ios_share_rounded, color: Color(0xFFFFD700)),
            label: const Text('공유', style: TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 챔스 + 한국 게임앱 다크 배경
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.4),
                radius: 1.5,
                colors: [
                  Color(0xFF1A0A3A), // 딥 퍼플
                  Color(0xFF0D0A2A), // 다크 네이비 퍼플
                  Color(0xFF050510), // 거의 검정
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          // 별빛 파티클 배경
          AnimatedBuilder(
            animation: _starController,
            builder: (context, child) {
              return CustomPaint(
                painter: _StarFieldPainter(_starController.value),
                size: Size.infinite,
              );
            },
          ),
          // 컨페티 애니메이션
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) {
              return CustomPaint(
                painter: ConfettiPainter(_confettiController.value),
                size: Size.infinite,
              );
            },
          ),
          // 메인 카드
          Center(
            child: ScaleTransition(
              scale: _scaleAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
                child: _buildMvpCard(context),
              ),
            ),
          ),
          // 하단 공유 버튼
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [const Color(0xFF050510).withValues(alpha: 0.98), const Color(0xFF050510).withValues(alpha: 0.0)],
                ),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Row(children: [
                              Icon(Icons.camera_alt_rounded, color: Colors.white),
                              SizedBox(width: 8),
                              Text('인스타에 공유합니다! 📸', style: TextStyle(fontWeight: FontWeight.w800)),
                            ]),
                            backgroundColor: const Color(0xFFE040FB),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                      icon: const Icon(Icons.camera_alt_rounded, size: 22),
                      label: const Text('인스타에 자랑하기 📸', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7C3AED),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 12,
                        shadowColor: const Color(0xFF7C3AED).withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMvpCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFD700), // 골드
            Color(0xFF9B59B6), // 퍼플
            Color(0xFF4A00A0), // 딥 퍼플
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFFFD700),
            blurRadius: 30,
            spreadRadius: 2,
            offset: Offset(0, 0),
          ),
          BoxShadow(
            color: Color(0xFF7C3AED),
            blurRadius: 60,
            spreadRadius: 10,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E0A4A), // 딥 퍼플
              Color(0xFF0D0A2E), // 다크 네이비
              Color(0xFF080818), // 거의 검정
            ],
          ),
        ),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // THE TEN 로고
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.5)),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFFFD700).withValues(alpha: 0.2), blurRadius: 8),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('⚽', style: TextStyle(fontSize: 12)),
                      SizedBox(width: 4),
                      Text(
                        'THE TEN',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF00FF88),
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // MOM / MVP 타이틀
            AnimatedBuilder(
              animation: _starAnim,
              builder: (context, child) {
                return Transform.scale(
                  scale: _starAnim.value,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFF4A00A0)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.6), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7C3AED).withValues(alpha: 0.6),
                          blurRadius: 16, spreadRadius: 2),
                      ],
                    ),
                    child: const Text(
                      '⭐ MAN OF THE MATCH ⭐',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            // 스마일 캐릭터 (플랩풋볼 MOM 스타일)
            Stack(
              alignment: Alignment.center,
              children: [
                // 빛나는 후광 애니메이션
                AnimatedBuilder(
                  animation: _starController,
                  builder: (context, child) {
                    return Container(
                      width: 190 + _starController.value * 14,
                      height: 190 + _starController.value * 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFFFD700).withValues(alpha: 0.5 + _starController.value * 0.2),
                            const Color(0xFF7C3AED).withValues(alpha: 0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    );
                  },
                ),
                // 세리머니 캐릭터 이미지 (인스타 공유용)
                Image.asset(
                  'assets/images/mvp_ceremony_character.png',
                  width: 180,
                  height: 180,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => Image.network(
                    'https://www.genspark.ai/api/files/s/e5Fvq3WO?cache_control=3600',
                    width: 180, height: 180, fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Text('💪', style: TextStyle(fontSize: 80)),
                  ),
                ),
                // 트로피 배지 (우측 하단)
                const Positioned(
                  right: 2, bottom: 6,
                  child: Text('🏆', style: TextStyle(fontSize: 28)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // 선수 이름 (골드 + 반짝반짝 효과)
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFFFFF), Color(0xFFFFD700)],
                stops: [0.0, 0.5, 1.0],
              ).createShader(bounds),
              child: Text(
                widget.mvp.playerName,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 6),
            // 팀명
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.4)),
              ),
              child: Text(
                widget.mvp.teamName,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFFE0C8FF),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // 투표 수 및 별 장식
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...List.generate(5, (i) => AnimatedBuilder(
                  animation: _starController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: i == 2 ? 1.0 + (_starController.value * 0.2) : 1.0,
                      child: Icon(
                        Icons.star_rounded,
                        color: const Color(0xFFFFD700),
                        size: i == 2 ? 30 : 22,
                      ),
                    );
                  },
                )),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF4A00A0)],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.5)),
              ),
              child: Text(
                '${widget.mvp.voteCount}표 획득',
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFFFFD700),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 화려한 별 장식
            const Text('✨ ⭐ ✨ ⭐ ✨',
              style: TextStyle(fontSize: 22, letterSpacing: 6)),
            const SizedBox(height: 16),
            // 구분선 (골드)
            Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFFFFD700).withValues(alpha: 0.8),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 하단 THE TEN 브랜딩
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THE TEN',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFD700),
                        letterSpacing: 2,
                      ),
                    ),
                    Text(
                      '축구 팀 매칭 플랫폼',
                      style: TextStyle(fontSize: 10, color: Color(0xFFB39DDB)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFFFD700).withValues(alpha: 0.4)),
                  ),
                  child: const Text('⚽', style: TextStyle(fontSize: 22)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 별빛 파티클 배경 페인터 (챔스 스타일)
class _StarFieldPainter extends CustomPainter {
  final double progress;
  _StarFieldPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final positions = [
      [0.1, 0.1], [0.3, 0.05], [0.6, 0.08], [0.85, 0.12], [0.95, 0.25],
      [0.05, 0.35], [0.2, 0.45], [0.75, 0.3], [0.9, 0.5], [0.15, 0.6],
      [0.5, 0.55], [0.7, 0.65], [0.35, 0.75], [0.88, 0.78], [0.08, 0.85],
      [0.55, 0.88], [0.42, 0.2], [0.65, 0.42], [0.28, 0.9], [0.78, 0.92],
    ];
    for (int i = 0; i < positions.length; i++) {
      final twinkle = (math.sin(progress * math.pi * 2 + i * 0.8) + 1) / 2;
      final alpha = 0.2 + twinkle * 0.8;
      final radius = 1.0 + twinkle * 2.0;
      paint.color = (i % 3 == 0 ? const Color(0xFFFFD700) :
                     i % 3 == 1 ? const Color(0xFFE0C8FF) :
                     Colors.white).withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(positions[i][0] * size.width, positions[i][1] * size.height),
        radius, paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarFieldPainter old) => old.progress != progress;
}

// 컨페티 파티클 페인터
class ConfettiPainter extends CustomPainter {
  final double progress;
  static final List<_ConfettiParticle> _particles = List.generate(
    60,
    (i) => _ConfettiParticle(i),
  );

  ConfettiPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final y = (p.startY + progress * p.speed * size.height) % size.height;
      final x = p.startX * size.width + math.sin(progress * math.pi * 2 * p.frequency + p.phase) * p.amplitude;

      final paint = Paint()..color = p.color.withValues(alpha: 0.8);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * math.pi * 2 * p.rotSpeed);
      final rect = Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _ConfettiParticle {
  final double startX;
  final double startY;
  final double speed;
  final double frequency;
  final double phase;
  final double amplitude;
  final double size;
  final double rotSpeed;
  final Color color;

  static final _colors = [
    const Color(0xFFFFD700),
    const Color(0xFFFF6F00),
    const Color(0xFF4CAF50),
    const Color(0xFF2196F3),
    const Color(0xFFE040FB),
    const Color(0xFFFF1744),
    const Color(0xFFFFFFFF),
  ];

  _ConfettiParticle(int seed)
      : startX = (seed * 0.017) % 1.0,
        startY = (seed * 0.037) % 1.0,
        speed = 0.1 + (seed % 5) * 0.05,
        frequency = 1.0 + (seed % 3) * 0.5,
        phase = seed * 0.3,
        amplitude = 10.0 + (seed % 20),
        size = 6.0 + (seed % 8),
        rotSpeed = 0.5 + (seed % 3) * 0.5,
        color = _colors[seed % _colors.length];
}

// 팀 티어 공유 카드
class TeamShareCard extends StatefulWidget {
  final TeamModel team;
  final bool isDark;
  final int? rank;

  const TeamShareCard({super.key, required this.team, required this.isDark, this.rank});

  @override
  State<TeamShareCard> createState() => _TeamShareCardState();
}

class _TeamShareCardState extends State<TeamShareCard> with TickerProviderStateMixin {
  late AnimationController _glowController;
  late AnimationController _scaleController;
  late AnimationController _confettiController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _scaleController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _confettiController = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
    _scaleAnim = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _scaleController.forward();
  }

  @override
  void dispose() {
    _glowController.dispose();
    _scaleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tierColor = widget.team.tier.color;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('팀 카드', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('이미지가 저장되었습니다! 인스타에 공유해보세요 📸'),
                  backgroundColor: Color(0xFF4CAF50),
                ),
              );
            },
            icon: Icon(Icons.download_rounded, color: tierColor),
            label: Text('저장', style: TextStyle(color: tierColor, fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 배경
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.2,
                    colors: [
                      tierColor.withValues(alpha: 0.15 * _glowController.value + 0.05),
                      Colors.black,
                    ],
                  ),
                ),
              );
            },
          ),
          // 컨페티
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) {
              return CustomPaint(
                painter: ConfettiPainter(_confettiController.value),
                size: Size.infinite,
              );
            },
          ),
          // 카드
          Center(
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildTeamCard(context, tierColor),
              ),
            ),
          ),
          // 하단 버튼
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black, Colors.black.withValues(alpha: 0.0)],
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('인스타그램으로 공유합니다 📸'),
                            backgroundColor: Color(0xFFE040FB),
                          ),
                        );
                      },
                      icon: const Icon(Icons.camera_alt_rounded, size: 20),
                      label: const Text('인스타에 자랑하기', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE040FB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('링크가 복사되었습니다! 🔗')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF333333),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Icon(Icons.link_rounded, size: 22),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamCard(BuildContext context, Color tierColor) {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tierColor.withValues(alpha: 0.9),
                tierColor.withValues(alpha: 0.6),
                Colors.black87,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: tierColor.withValues(alpha: 0.4 + _glowController.value * 0.3),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black87,
                  Colors.black,
                ],
              ),
            ),
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // THE TEN 로고
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: tierColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: tierColor.withValues(alpha: 0.4)),
                      ),
                      child: const Text(
                        'THE TEN',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Colors.white70,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // 티어 아이콘 크게
                Text(
                  widget.team.tier.icon,
                  style: const TextStyle(fontSize: 52),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.team.tier.name,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: tierColor,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 16),
                // 팀 아바타
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            tierColor.withValues(alpha: 0.4 + _glowController.value * 0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [tierColor.withValues(alpha: 0.8), tierColor.withValues(alpha: 0.4)],
                        ),
                        boxShadow: [
                          BoxShadow(color: tierColor.withValues(alpha: 0.5), blurRadius: 20),
                        ],
                      ),
                    ),
                    Container(
                      width: 86,
                      height: 86,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF111111),
                      ),
                      child: Center(
                        child: Text(
                          widget.team.name.isNotEmpty ? widget.team.name[0] : 'T',
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            color: tierColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // 팀 이름
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [tierColor, Colors.white, tierColor],
                    stops: const [0.0, 0.5, 1.0],
                  ).createShader(bounds),
                  child: Text(
                    widget.team.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.team.region,
                  style: const TextStyle(fontSize: 13, color: Colors.white38),
                ),
                const SizedBox(height: 20),
                // 통계
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _BigStat(value: '${widget.team.winRate.toStringAsFixed(0)}%', label: '승률', color: const Color(0xFF69F0AE)),
                    Container(width: 1, height: 40, color: Colors.white12),
                    _BigStat(value: '${widget.team.wins}', label: '승', color: tierColor),
                    Container(width: 1, height: 40, color: Colors.white12),
                    _BigStat(value: '${widget.team.losses}', label: '패', color: const Color(0xFFFF5252)),
                  ],
                ),
                const SizedBox(height: 16),
                // 별 10개 진행상황
                Column(
                  children: [
                    Text(
                      '승급 진행 ${widget.team.rankStars}/10 ⭐',
                      style: TextStyle(fontSize: 12, color: tierColor, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(10, (i) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Icon(
                          i < widget.team.rankStars ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: i < widget.team.rankStars ? const Color(0xFFFFD700) : Colors.white.withValues(alpha: 0.15),
                          size: 22,
                        ),
                      )),
                    ),
                  ],
                ),
                if (widget.rank != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: tierColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: tierColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      '🏆 랭킹 #${widget.rank}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: tierColor,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        tierColor.withValues(alpha: 0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('⚽', style: TextStyle(fontSize: 18)),
                    SizedBox(width: 8),
                    Text(
                      '축구 팀 매칭 플랫폼',
                      style: TextStyle(fontSize: 11, color: Colors.white30),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BigStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _BigStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white38)),
      ],
    );
  }
}

// ignore: unused_element
class _CardStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CardStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (value.isNotEmpty)
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
