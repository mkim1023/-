import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../models/models.dart';

class StadiumScreen extends StatelessWidget {
  const StadiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDarkMode;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

    return Scaffold(
      appBar: AppBar(
        title: Text('경기장', style: TextStyle(fontWeight: FontWeight.w900, color: textColor)),
      ),
      body: provider.stadiums.isEmpty
          ? const EmptyStateWidget(emoji: '🏟️', title: '등록된 경기장이 없습니다', subtitle: '첫 번째 경기장을 등록해보세요!')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.stadiums.length,
              itemBuilder: (context, index) {
                final stadium = provider.stadiums[index];
                return _StadiumCard(stadium: stadium, isDark: isDark);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRegisterDialog(context, provider, isDark),
        backgroundColor: primaryColor,
        foregroundColor: isDark ? AppColors.darkBg : Colors.white,
        icon: const Icon(Icons.add_location_alt),
        label: const Text('경기장 등록', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }

  void _showRegisterDialog(BuildContext context, AppProvider provider, bool isDark) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final regionController = TextEditingController();
    final feeController = TextEditingController();
    int capacity = 22;
    bool hasChangingRoom = false;
    bool hasParking = false;
    bool hasShower = false;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 32,
          ),
          child: Column(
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
              Text('경기장 등록', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
              const SizedBox(height: 20),
              _buildTextField(nameController, '경기장 이름', textColor, subColor, isDark),
              const SizedBox(height: 12),
              _buildTextField(addressController, '주소', textColor, subColor, isDark),
              const SizedBox(height: 12),
              _buildTextField(regionController, '지역 (예: 서울, 부산)', textColor, subColor, isDark),
              const SizedBox(height: 12),
              _buildTextField(feeController, '시간당 요금 (원)', textColor, subColor, isDark, isNumber: true),
              const SizedBox(height: 20),
              Text('수용 인원', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.remove_circle_outline, color: isDark ? AppColors.neonGreen : AppColors.primaryGreen),
                    onPressed: () => setModalState(() => capacity = (capacity - 1).clamp(2, 50)),
                  ),
                  Text('$capacity명', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
                  IconButton(
                    icon: Icon(Icons.add_circle_outline, color: isDark ? AppColors.neonGreen : AppColors.primaryGreen),
                    onPressed: () => setModalState(() => capacity++),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('편의시설', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
              const SizedBox(height: 8),
              _buildCheckTile('🚿 샤워실', hasShower, (v) => setModalState(() => hasShower = v), isDark, textColor),
              _buildCheckTile('👔 탈의실', hasChangingRoom, (v) => setModalState(() => hasChangingRoom = v), isDark, textColor),
              _buildCheckTile('🚗 주차장', hasParking, (v) => setModalState(() => hasParking = v), isDark, textColor),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameController.text.isEmpty || addressController.text.isEmpty) return;
                    provider.registerStadium(
                      name: nameController.text,
                      address: addressController.text,
                      region: regionController.text,
                      capacity: capacity,
                      hasChangingRoom: hasChangingRoom,
                      hasParking: hasParking,
                      hasShower: hasShower,
                      hourlyFee: int.tryParse(feeController.text) ?? 0,
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('경기장이 등록되었습니다!')),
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

  Widget _buildTextField(TextEditingController controller, String hint, Color textColor, Color subColor, bool isDark, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: subColor),
      ),
    );
  }

  Widget _buildCheckTile(String label, bool value, Function(bool) onChanged, bool isDark, Color textColor) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(label, style: TextStyle(fontSize: 15, color: textColor)),
            const Spacer(),
            Icon(
              value ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: value ? (isDark ? AppColors.neonGreen : AppColors.primaryGreen) : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

class _StadiumCard extends StatelessWidget {
  final StadiumModel stadium;
  final bool isDark;

  const _StadiumCard({required this.stadium, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final primaryColor = isDark ? AppColors.neonGreen : AppColors.primaryGreen;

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
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.stadium, color: primaryColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stadium.name,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: textColor)),
                    const SizedBox(height: 2),
                    Text(stadium.region,
                      style: TextStyle(fontSize: 12, color: subColor)),
                  ],
                ),
              ),
              if (stadium.rating > 0)
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.gold),
                    const SizedBox(width: 2),
                    Text(stadium.rating.toStringAsFixed(1),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: textColor)),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(stadium.address, style: TextStyle(fontSize: 13, color: subColor)),
          const SizedBox(height: 10),
          Row(
            children: [
              _InfoChip(label: '${stadium.capacity}명', icon: Icons.people, isDark: isDark),
              const SizedBox(width: 8),
              if (stadium.hourlyFee > 0)
                _InfoChip(
                  label: '${(stadium.hourlyFee / 10000).toStringAsFixed(0)}만원/시간',
                  icon: Icons.payments,
                  isDark: isDark,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              if (stadium.hasShower) _FacilityTag(label: '🚿 샤워실', isDark: isDark),
              if (stadium.hasChangingRoom) _FacilityTag(label: '👔 탈의실', isDark: isDark),
              if (stadium.hasParking) _FacilityTag(label: '🚗 주차장', isDark: isDark),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isDark;

  const _InfoChip({required this.label, required this.icon, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final subColor = isDark ? AppColors.darkTextSub : AppColors.lightTextSub;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: subColor),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: subColor)),
      ],
    );
  }
}

class _FacilityTag extends StatelessWidget {
  final String label;
  final bool isDark;

  const _FacilityTag({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSub : AppColors.lightTextSub)),
    );
  }
}
