import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';
import '../mvp/mvp_screen.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> with SingleTickerProviderStateMixin {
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

    return Scaffold(
      appBar: AppBar(
        title: Text('팀', style: TextStyle(fontWeight: FontWeight.w900, color: textColor)),
        actions: [
          IconButton(
            icon: Icon(Icons.group_add, color: primaryColor),
            onPressed: () => _showCreateTeamDialog(context, provider, isDark),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
          indicatorColor: primaryColor,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(text: '팀 목록'),
            Tab(text: '내 팀'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _AllTeamsTab(provider: provider, isDark: isDark),
          _MyTeamTab(provider: provider, isDark: isDark),
        ],
      ),
    );
  }

  void _showCreateTeamDialog(BuildContext context, AppProvider provider, bool isDark) {
    final nameController = TextEditingController();
    final regionController = TextEditingController();
    final descController = TextEditingController();
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 32,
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
            const SizedBox(height: 20),
            Text('팀 만들기', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(hintText: '팀 이름', hintStyle: TextStyle(color: subColor)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: regionController,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(hintText: '지역 (예: 서울, 부산)', hintStyle: TextStyle(color: subColor)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              style: TextStyle(color: textColor),
              maxLines: 2,
              decoration: InputDecoration(hintText: '팀 소개', hintStyle: TextStyle(color: subColor)),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  if (nameController.text.isEmpty) return;
                  provider.createTeam(nameController.text, regionController.text, descController.text);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${nameController.text} 팀이 생성되었습니다!')),
                  );
                },
                child: const Text('팀 만들기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllTeamsTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  const _AllTeamsTab({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.teams.length,
      itemBuilder: (context, index) {
        final team = provider.teams[index];
        return TeamCard(
          team: team,
          onTap: () => _showTeamDetail(context, team, provider, isDark),
        );
      },
    );
  }

  void _showTeamDetail(BuildContext context, TeamModel team, AppProvider provider, bool isDark) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;
    final isMyTeam = provider.currentTeamId == team.id;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(24),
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
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: primaryColor, width: 2),
                  ),
                  child: Center(
                    child: Text(team.name[0],
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: primaryColor)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(team.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: textColor)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          TierBadge(tier: team.tier),
                          const SizedBox(width: 8),
                          Icon(Icons.location_on, size: 14, color: subColor),
                          Text(team.region, style: TextStyle(fontSize: 13, color: subColor)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  WinRateIndicator(wins: team.wins, draws: team.draws, losses: team.losses),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, size: 16, color: primaryColor),
                      const SizedBox(width: 4),
                      Text('랭크 별 ${team.rankStars}/10',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor)),
                      const Spacer(),
                      StarProgressBar(stars: team.rankStars),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(team.description, style: TextStyle(fontSize: 14, color: subColor)),
            const SizedBox(height: 24),
            if (!isMyTeam)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    provider.requestJoinTeam(team.id, '가입을 원합니다!');
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('가입 신청을 보냈습니다!')),
                    );
                  },
                  child: const Text('가입 신청하기'),
                ),
              ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TeamShareCard(team: team, isDark: isDark)),
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('팀 카드 공유하기 📸', style: TextStyle(fontWeight: FontWeight.w800)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: isDark ? AppColors.neonGreen : AppColors.primaryGreen),
                  foregroundColor: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyTeamTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  const _MyTeamTab({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final myTeam = provider.currentTeamId != null
        ? provider.getTeamById(provider.currentTeamId!)
        : null;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    if (myTeam == null) {
      return EmptyStateWidget(
        emoji: '⚽',
        title: '소속 팀이 없습니다',
        subtitle: '팀을 만들거나 가입해보세요!',
        buttonText: '팀 목록 보기',
        onButton: () {},
      );
    }

    final joinRequests = provider.getTeamJoinRequests(myTeam.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 내 팀 정보
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56, height: 56,
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(color: primaryColor, width: 2),
                      ),
                      child: Center(
                        child: Text(myTeam.name[0],
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: primaryColor)),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(myTeam.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
                          Row(
                            children: [
                              TierBadge(tier: myTeam.tier),
                              const SizedBox(width: 8),
                              Text(myTeam.region, style: TextStyle(fontSize: 13, color: subColor)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                WinRateIndicator(wins: myTeam.wins, draws: myTeam.draws, losses: myTeam.losses),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.star_rounded, size: 16, color: primaryColor),
                    const SizedBox(width: 4),
                    Text('랭크 별 ${myTeam.rankStars}/10',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
                    const Spacer(),
                    StarProgressBar(stars: myTeam.rankStars),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 가입 신청 목록 (팀 대표만)
          if (myTeam.leaderId == provider.currentUser?.id && joinRequests.isNotEmpty) ...[
            SectionHeader(title: '📩 가입 신청 ${joinRequests.length}건'),
            const SizedBox(height: 10),
            ...joinRequests.map((req) {
              final user = provider.getUserById(req.userId);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(user?.name[0] ?? '?',
                          style: TextStyle(fontWeight: FontWeight.w900, color: primaryColor)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.name ?? '알 수 없음',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
                          if (req.message != null)
                            Text(req.message!, style: TextStyle(fontSize: 12, color: subColor)),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            provider.respondJoinRequest(req.id, true);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('가입을 승인했습니다!')),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(60, 36),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text('승인', style: TextStyle(fontSize: 13)),
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton(
                          onPressed: () => provider.respondJoinRequest(req.id, false),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(60, 36),
                            padding: EdgeInsets.zero,
                            side: BorderSide(color: AppColors.error),
                          ),
                          child: Text('거절', style: TextStyle(fontSize: 13, color: AppColors.error)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),
          ],

          // 팀 카드 공유 버튼
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TeamShareCard(team: myTeam, isDark: isDark)),
              ),
              icon: const Icon(Icons.share),
              label: const Text('팀 카드 인스타 공유 📸', style: TextStyle(fontWeight: FontWeight.w800)),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                foregroundColor: isDark ? AppColors.darkBg : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 팀원 목록
          SectionHeader(title: '👥 팀원 ${myTeam.memberIds.length}명'),
          const SizedBox(height: 10),
          ...myTeam.memberIds.map((memberId) {
            final member = provider.getUserById(memberId);
            final isLeader = memberId == myTeam.leaderId;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: isLeader ? AppColors.gold.withValues(alpha: 0.15) : primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(member?.name[0] ?? '?',
                        style: TextStyle(fontWeight: FontWeight.w900,
                          color: isLeader ? AppColors.gold : primaryColor)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(member?.name ?? '알 수 없음',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textColor)),
                            if (isLeader) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.gold, width: 1),
                                ),
                                child: const Text('대표', style: TextStyle(fontSize: 11, color: AppColors.gold, fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ],
                        ),
                        if (member?.preferredPosition != null)
                          PositionBadge(position: member!.preferredPosition!),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
