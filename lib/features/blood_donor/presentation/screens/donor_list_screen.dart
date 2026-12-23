import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/donor_model.dart';
import '../controllers/donor_controller.dart';

class DonorListScreen extends ConsumerStatefulWidget {
  const DonorListScreen({super.key});

  @override
  ConsumerState<DonorListScreen> createState() =>
      _DonorListScreenState();
}

class _DonorListScreenState extends ConsumerState<DonorListScreen> {
  static const Color primaryRed = Color(0xFFD50019);

  // Blood groups
  final List<String> bloodGroups = const [
    'A+', 'O+', 'B+', 'AB+', 'A-', 'O-', 'B-', 'AB-',
  ];

  // Selected blood groups
  final Set<String> selectedBloodGroups = {};

  // Scroll controller for pagination
  final ScrollController _scrollController = ScrollController();

  // Filter donors by selected blood groups
  List<DonorModel> filterDonors(List<DonorModel> donors) {
    if (selectedBloodGroups.isEmpty) {
      return donors;
    }

    return donors.where((donor) {
      return selectedBloodGroups.contains(
        donor.bloodGroup.toUpperCase(),
      );
    }).toList();
  }

  // Select or unselect blood groups
  void toggleBloodGroup(String group) {
    setState(() {
      if (selectedBloodGroups.contains(group)) {
        selectedBloodGroups.remove(group);
      } else {
        selectedBloodGroups.add(group);
      }
    });
  }

  @override
  void initState() {
    super.initState();

    // Listen to scroll position for pagination
    _scrollController.addListener(_onScroll);
  }

  // Load next page when user reaches near bottom
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 300) {
      ref.read(donorControllerProvider.notifier).loadNextPage();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    // Listen to donor data from Riverpod
    final donorState = ref.watch(donorControllerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header section
          Container(
            height: 126 + topPadding,
            width: double.infinity,
            color: primaryRed,
            padding: EdgeInsets.only(
              top: topPadding,
              left: 21,
              right: 21,
            ),
            child: Align(
              alignment: const Alignment(0, -0.15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'BLOOD FINDER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Filter screen will be added next',
                          ),
                        ),
                      );
                    },
                    child: const Row(
                      children: [
                        Icon(
                          Icons.filter_list,
                          color: Colors.white,
                          size: 25,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'FILTERS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Blood group selection section
          Transform.translate(
            offset: const Offset(0, -8),
            child: Container(
              height: 60,
              width: double.infinity,
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(32),
                  bottomLeft: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final circleWidth =
                      (constraints.maxWidth - 32) / 6;

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: bloodGroups.length,
                    itemBuilder: (context, index) {
                      final group = bloodGroups[index];

                      final selected =
                      selectedBloodGroups.contains(group);

                      return GestureDetector(
                        onTap: () => toggleBloodGroup(group),
                        child: Container(
                          width: circleWidth,
                          height: 40,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected
                                ? primaryRed
                                : const Color(0xFFF2F2F2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            group,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),

          // API data section
          Expanded(
            child: donorState.when(
              // Loading state
              loading: () => const Center(
                child: CircularProgressIndicator(
                  color: primaryRed,
                ),
              ),

              // Error state
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 40,
                      ),
                      const SizedBox(height: 10),
                      const Text('Failed to load donors'),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () {
                          ref
                              .read(donorControllerProvider.notifier)
                              .refreshDonors();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),

              // Success state
              data: (pageData) {
                final donors = pageData.donors;

                // Apply blood group filter
                final filteredDonors = filterDonors(donors);

                if (filteredDonors.isEmpty) {
                  return const Center(
                    child: Text(
                      'No donors found',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 21,
                  ),

                  // Extra item for bottom loading indicator
                  itemCount: filteredDonors.length +
                      (pageData.nextPageUrl != null ? 1 : 0),

                  separatorBuilder: (context, index) {
                    return const Divider(
                      height: 1,
                      color: Color(0xFFF0F0F0),
                    );
                  },

                  itemBuilder: (context, index) {
                    // Bottom loading indicator
                    if (index == filteredDonors.length) {
                      return SizedBox(
                        height: 65,
                        child: Center(
                          child: pageData.isLoadingMore
                              ? const CircularProgressIndicator(
                            color: primaryRed,
                          )
                              : const SizedBox.shrink(),
                        ),
                      );
                    }

                    final donor = filteredDonors[index];

                    return _DonorItem(
                      donor: donor,

                      // Open Donor Details
                      onTap: () {
                        context.push(
                          '/donor-details',
                          extra: donor,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Individual donor row
class _DonorItem extends StatelessWidget {
  final DonorModel donor;
  final VoidCallback onTap;

  const _DonorItem({
    required this.donor,
    required this.onTap,
  });

  // Open phone dialer
  Future<void> _makePhoneCall(BuildContext context) async {
    if (donor.phoneNumber.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Phone number is not available'),
        ),
      );
      return;
    }

    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: donor.phoneNumber.trim(),
    );

    try {
      final launched = await launchUrl(phoneUri);

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open phone dialer'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open phone dialer'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 74,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            // Blood group circle
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE5E5E5),
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                donor.bloodGroup,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),

            const SizedBox(width: 15),

            // Donor information
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    donor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    donor.department,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF999999),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Call button - separate from donor details tap
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _makePhoneCall(context),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFF2F2F2),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.phone,
                  color: Colors.black,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
