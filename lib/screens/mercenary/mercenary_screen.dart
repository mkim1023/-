import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';

class MercenaryScreen extends StatefulWidget {
  const MercenaryScreen({super.key});

  @override
  State<MercenaryScreen> createState() => _MercenaryScreenState();
}

class _MercenaryScreenState extends State<MercenaryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Position? _selectedPosition;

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
        title: Text('용병 & 심판', style: TextStyle(fontWeight: FontWeight.w900, color: textColor)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: isDark ? AppColors.darkTextSub : AppColors.lightTextSub,
          indicatorColor: primaryColor,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800),
          tabs: const [
            Tab(text: '🗡️ 용병 구하기'),
            Tab(text: '🏳️ 심판 구하기'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MercenaryTab(
            provider: provider,
            isDark: isDark,
            selectedPosition: _selectedPosition,
            onPositionChanged: (p) => setState(() => _selectedPosition = p),
          ),
          _RefereeTab(provider: provider, isDark: isDark),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRegisterDialog(context, provider, isDark),
        backgroundColor: primaryColor,
        foregroundColor: isDark ? AppColors.darkBg : Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('등록하기', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }

  void _showRegisterDialog(BuildContext context, AppProvider provider, bool isDark) {
    bool asMercenary = true;
    Position selectedPos = Position.fwd;
    bool hasLicense = false;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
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
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black26,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('등록 유형', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => asMercenary = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: asMercenary
                              ? (isDark ? AppColors.neonGreen : AppColors.primaryGreen)
                              : (isDark ? AppColors.darkCard : AppColors.lightBg),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text('🗡️ 용병 등록',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: asMercenary ? (isDark ? AppColors.darkBg : Colors.white) : textColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModalState(() => asMercenary = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: !asMercenary
                              ? AppColors.gold
                              : (isDark ? AppColors.darkCard : AppColors.lightBg),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text('🏳️ 심판 등록',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: !asMercenary ? Colors.black : textColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (asMercenary) ...[
                Text('포지션 선택', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                const SizedBox(height: 10),
                Row(
                  children: Position.values.map((pos) {
                    final selected = selectedPos == pos;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => selectedPos = pos),
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selected ? pos.color.withValues(alpha: 0.2) : (isDark ? AppColors.darkCard : AppColors.lightBg),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? pos.color : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(pos.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                color: selected ? pos.color : textColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ] else ...[
                Text('자격증 보유 여부', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => hasLicense = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: hasLicense ? AppColors.gold.withValues(alpha: 0.2) : (isDark ? AppColors.darkCard : AppColors.lightBg),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: hasLicense ? AppColors.gold : Colors.transparent, width: 2),
                          ),
                          child: Center(
                            child: Text('🏅 자격증 있음',
                              style: TextStyle(fontWeight: FontWeight.w800, color: hasLicense ? AppColors.gold : textColor)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => hasLicense = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !hasLicense ? AppColors.info.withValues(alpha: 0.2) : (isDark ? AppColors.darkCard : AppColors.lightBg),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: !hasLicense ? AppColors.info : Colors.transparent, width: 2),
                          ),
                          child: Center(
                            child: Text('일반 심판',
                              style: TextStyle(fontWeight: FontWeight.w800, color: !hasLicense ? AppColors.info : textColor)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, size: 16, color: AppColors.info),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '자격증 있음: 8만원/경기\n일반 심판: 5만원/경기',
                          style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (asMercenary) {
                      provider.registerAsMercenary(selectedPos);
                    } else {
                      provider.registerAsReferee(hasLicense);
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(asMercenary ? '용병으로 등록되었습니다!' : '심판으로 등록되었습니다!')),
                    );
                  },
                  child: const Text('등록 완료'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MercenaryTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  final Position? selectedPosition;
  final Function(Position?) onPositionChanged;

  const _MercenaryTab({
    required this.provider,
    required this.isDark,
    required this.selectedPosition,
    required this.onPositionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final mercenaries = provider.getMercenariesByPosition(selectedPosition);
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    return Column(
      children: [
        // 포지션 필터
        Container(
          color: isDark ? AppColors.darkBg : AppColors.lightBg,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: '전체',
                  selected: selectedPosition == null,
                  color: primaryColor,
                  isDark: isDark,
                  onTap: () => onPositionChanged(null),
                ),
                const SizedBox(width: 8),
                ...Position.values.map((pos) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterChip(
                    label: pos.name,
                    selected: selectedPosition == pos,
                    color: pos.color,
                    isDark: isDark,
                    onTap: () => onPositionChanged(pos),
                  ),
                )),
              ],
            ),
          ),
        ),
        Expanded(
          child: mercenaries.isEmpty
              ? const EmptyStateWidget(emoji: '🗡️', title: '등록된 용병이 없습니다', subtitle: '용병으로 등록해보세요!')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: mercenaries.length,
                  itemBuilder: (context, index) {
                    final user = mercenaries[index];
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
                            width: 52, height: 52,
                            decoration: BoxDecoration(
                              color: user.preferredPosition?.color.withValues(alpha: 0.15) ?? primaryColor.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: user.preferredPosition?.color ?? primaryColor,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(user.name[0],
                                style: TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w900,
                                  color: user.preferredPosition?.color ?? primaryColor,
                                )),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(user.name,
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
                                    const SizedBox(width: 8),
                                    if (user.preferredPosition != null)
                                      PositionBadge(position: user.preferredPosition!),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.star_rounded, size: 14, color: AppColors.gold),
                                    const SizedBox(width: 2),
                                    Text(
                                      user.mercenaryRating.toStringAsFixed(1),
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textColor),
                                    ),
                                    Text(' (${user.mercenaryGames}경기)',
                                      style: TextStyle(fontSize: 12, color: subColor)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              minimumSize: Size.zero,
                            ),
                            child: const Text('섭외하기', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _RefereeTab extends StatelessWidget {
  final AppProvider provider;
  final bool isDark;
  const _RefereeTab({required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final referees = provider.getReferees();
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    if (referees.isEmpty) {
      return const EmptyStateWidget(emoji: '🏳️', title: '등록된 심판이 없습니다', subtitle: '심판으로 등록해보세요!');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: referees.length,
      itemBuilder: (context, index) {
        final referee = referees[index];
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
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold, width: 2),
                ),
                child: Center(
                  child: Text(referee.name[0],
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.gold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(referee.name,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
                        const SizedBox(width: 8),
                        if (referee.hasRefereeLicense)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.gold, width: 1),
                            ),
                            child: const Text('🏅 자격증',
                              style: TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w700)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 14, color: AppColors.gold),
                        const SizedBox(width: 2),
                        Text(referee.refereeRating.toStringAsFixed(1),
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: textColor)),
                        Text(' (${referee.refereeGames}경기)',
                          style: TextStyle(fontSize: 12, color: subColor)),
                        const Spacer(),
                        Text(
                          '${referee.refereeBasePay ~/ 10000}만원/경기',
                          style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.neonGreen : AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                ),
                child: const Text('섭외하기', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : (isDark ? AppColors.darkCard : AppColors.lightCard),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : Colors.transparent, width: 1.5),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : (isDark ? AppColors.darkTextSub : AppColors.lightTextSub),
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
