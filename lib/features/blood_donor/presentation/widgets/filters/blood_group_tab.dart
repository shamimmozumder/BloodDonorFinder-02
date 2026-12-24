import 'package:flutter/material.dart';

class BloodGroupTab extends StatelessWidget {
  final List<String> bloodGroups;
  final Set<String> selectedGroups;
  final ValueChanged<String> onToggle;

  const BloodGroupTab({
    super.key,
    required this.bloodGroups,
    required this.selectedGroups,
    required this.onToggle,
  });

  static const Color primaryRed = Color(0xFFD10019);
  static const Color textGrey = Color(0xFF707579);
  static const Color borderGrey = Color(0xFFE6E6E6);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.only(
        left: 20,
        right: 20,
        top: 40,
        bottom: 20,
      ),
      itemCount: bloodGroups.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 120,
        crossAxisSpacing: 0,
        mainAxisSpacing: 0,
      ),
      itemBuilder: (context, index) {
        final group = bloodGroups[index];
        final isSelected = selectedGroups.contains(group);

        return Center(
          child: GestureDetector(
            onTap: () => onToggle(group),
            child: Container(
              width: 80,
              height: 80,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? primaryRed : Colors.white,
                border: Border.all(
                  color: isSelected ? primaryRed : borderGrey,
                  width: 0.6,
                ),
              ),
              child: Text(
                group,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : textGrey,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
