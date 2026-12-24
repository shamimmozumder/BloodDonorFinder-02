import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/donor_controller.dart';
import '../widgets/filters/blood_group_tab.dart';

class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({super.key});

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen>
    with SingleTickerProviderStateMixin {
  static const Color primaryRed = Color(0xFFD10019);
  static const Color headerColor = Color(0xFFF6F6F6);
  static const Color greyText = Color(0xFFAAAAAA);

  late final TabController _tabController;

  // No blood group is selected initially.
  final Set<String> selectedBloodGroups = {};

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 3,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void toggleBloodGroup(String group) {
    setState(() {
      if (selectedBloodGroups.contains(group)) {
        selectedBloodGroups.remove(group);
      } else {
        selectedBloodGroups.add(group);
      }
    });
  }

  Widget _buildSelectedChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: selectedBloodGroups.map((group) {
          return Container(
            height: 26,
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFEAECEB),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Text(
              group,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF707579),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _applyFilters() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Blood group selection saved'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloodGroupState = ref.watch(bloodGroupControllerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header
            Container(
              color: headerColor,
              child: Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 27,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Text(
                            'Filter by',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Three tabs
                  SizedBox(
                    height: 39,
                    child: TabBar(
                      controller: _tabController,
                      indicatorColor: primaryRed,
                      indicatorWeight: 2,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: primaryRed,
                      unselectedLabelColor: greyText,
                      labelPadding: EdgeInsets.zero,
                      labelStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                      tabs: const [
                        Tab(text: 'BLOOD GROUP'),
                        Tab(text: 'COMPANY'),
                        Tab(text: 'GENDER'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Tab content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Blood Group API content
                  bloodGroupState.when(
                    loading: () {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: primaryRed,
                        ),
                      );
                    },
                    error: (error, stackTrace) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Unable to load blood groups.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () {
                                ref
                                    .read(
                                  bloodGroupControllerProvider.notifier,
                                )
                                    .refreshBloodGroups();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryRed,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    },
                    data: (bloodGroups) {
                      if (bloodGroups.isEmpty) {
                        return const Center(
                          child: Text('No blood groups found.'),
                        );
                      }

                      return BloodGroupTab(
                        bloodGroups: bloodGroups,
                        selectedGroups: selectedBloodGroups,
                        onToggle: toggleBloodGroup,
                      );
                    },
                  ),

                  // Company tab - next step
                  const SizedBox.expand(),

                  // Gender tab - next step
                  const SizedBox.expand(),
                ],
              ),
            ),

            // Selected chips section
            Container(
              height: 44,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 21,
              ),
              alignment: Alignment.centerLeft,
              color: Colors.white,
              child: _buildSelectedChips(),
            ),

            // Apply button
            SizedBox(
              height: 56,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
                child: const Text(
                  'APPLY',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
