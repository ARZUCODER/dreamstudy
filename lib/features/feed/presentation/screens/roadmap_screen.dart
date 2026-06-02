import 'dart:math';
// Chiziqni uzuq-uzuq (dash) qilish effekti
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/presentation/widgets/custom_drawer.dart';
import '../../domain/entities/test_set_entity.dart';
import '../providers/feed_provider.dart';

class RoadmapScreen extends ConsumerStatefulWidget {
  const RoadmapScreen({super.key});

  @override
  ConsumerState<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends ConsumerState<RoadmapScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late AnimationController _starController;
  bool _isFilterVisible = false;

  final List<String> _planetAssets =[
    'assets/planets/planet_1.png',
    'assets/planets/planet_2.png',
    'assets/planets/planet_3.png',
    'assets/planets/planet_4.png',
    'assets/planets/planet_5.png',
    'assets/planets/planet_6.png',
    'assets/planets/planet_7.png',
    'assets/planets/planet_8.png',

  ];

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(vsync: this, duration: const Duration(seconds: 15))..repeat();
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  Widget _buildTypeTab(String title, String activeType) {
    final isSelected = activeType == title;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(feedTypeFilterProvider.notifier).state = title;
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: isSelected ? const Color(0xFFF59E0B) : Colors.transparent, width: 3)),
            color: isSelected ? const Color(0xFFF59E0B).withOpacity(0.1) : Colors.transparent,
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);
    final activeFilter = ref.watch(feedCategoryFilterProvider);
    final activeType = ref.watch(feedTypeFilterProvider);
    final allAvailableCategories = ref.watch(availableCategoriesProvider);

    Set<String> filterCategories = {};
    if (allAvailableCategories.hasValue) {
      filterCategories = allAvailableCategories.value!.toSet();
    }
    final List<String> categoryTabs =['Barchasi', ...filterCategories];

    return Scaffold(
      key: _scaffoldKey,
      drawer: const CustomDrawer(),
      backgroundColor: const Color(0xFF0B0F19),
      body: Stack(
        children:[
          AnimatedBuilder(
            animation: _starController,
            builder: (context, child) {
              return CustomPaint(
                painter: _SpaceStarsPainter(_starController.value),
                size: Size.infinite,
              );
            },
          ),

          SafeArea(
            child: Column(
              children:[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children:[
                      IconButton(
                        icon: const Icon(Icons.menu_rounded, color: Colors.white),
                        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                      ),
                      const Expanded(
                        child: Text("Galaktik Xarita", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.filter_list_rounded, color: Color(0xFFF59E0B)),
                        onPressed: () => setState(() => _isFilterVisible = !_isFilterVisible),
                      ),
                    ],
                  ),
                ),

                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: _isFilterVisible ? 120 : 0,
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Container(
                      color: const Color(0xFF1E293B).withOpacity(0.8),
                      child: Column(
                        children:[
                          Row(children:[_buildTypeTab('Barchasi', activeType), _buildTypeTab('Asosiy', activeType), _buildTypeTab('Majburiy', activeType)]),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 40,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: categoryTabs.length,
                              itemBuilder: (context, index) {
                                final category = categoryTabs[index];
                                final isSelected = activeFilter == category;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: ChoiceChip(
                                    label: Text(category),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      if (selected) ref.read(feedCategoryFilterProvider.notifier).state = category;
                                    },
                                    selectedColor: const Color(0xFFF59E0B),
                                    backgroundColor: const Color(0xFF0F172A),
                                    labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF94A3B8), fontWeight: isSelected ? FontWeight.bold : FontWeight.w500),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isSelected ? const Color(0xFFF59E0B) : Colors.transparent)),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: feedState.when(
                    data: (testSets) {
                      if (testSets.isEmpty) {
                        return const Center(child: Text("Hozircha testlar topilmadi.", style: TextStyle(color: Color(0xFF94A3B8))));
                      }
                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        itemCount: testSets.length,
                        itemBuilder: (context, index) {
                          final testSet = testSets[index];
                          final assetPath = _planetAssets[index % _planetAssets.length];
                          final isLeft = index % 2 == 0;

                          return _buildPlanetNode(context, testSet, assetPath, isLeft, index == testSets.length - 1);
                        },
                      );
                    },
                    error: (err, stack) => Center(child: Text('Xatolik: $err', style: const TextStyle(color: Colors.red))),
                    loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanetNode(BuildContext context, TestSetEntity testSet, String assetPath, bool isLeft, bool isLast) {
    final align = isLeft ? Alignment.centerLeft : Alignment.centerRight;
    final padding = isLeft ? const EdgeInsets.only(left: 40, right: 20) : const EdgeInsets.only(left: 20, right: 40);

    return SizedBox(
      height: 180,
      child: Stack(
        children:[
          if (!isLast)
            Positioned(
              top: 90,
              bottom: -90,
              left: isLeft ? MediaQuery.of(context).size.width * 0.3 : null,
              right: isLeft ? null : MediaQuery.of(context).size.width * 0.3,
              child: CustomPaint(
                size: Size(MediaQuery.of(context).size.width * 0.4, 180),
                painter: _CosmicPathPainter(isLeftToRight: isLeft),
              ),
            ),

          Align(
            alignment: align,
            child: Padding(
              padding: padding,
              child: GestureDetector(
                onTap: () => context.push('/play-test', extra: testSet),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children:[
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow:[
                          BoxShadow(
                            color: const Color(0xFFF59E0B).withOpacity(0.3),
                            blurRadius: 30,
                            spreadRadius: 5,
                          )
                        ],
                      ),
                      child: Image.asset(assetPath, fit: BoxFit.contain, errorBuilder: (c,e,s) => const Icon(Icons.public, size: 80, color: Colors.blue)),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B).withOpacity(0.8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.5)),
                      ),
                      child: Text(
                        testSet.topicId,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpaceStarsPainter extends CustomPainter {
  final double animationValue;
  _SpaceStarsPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final Random random = Random(42);
    final paint = Paint()..color = Colors.white;

    for (int i = 0; i < 150; i++) {
      final x = random.nextDouble() * size.width;
      final y = (random.nextDouble() * size.height + (animationValue * size.height * 0.5)) % size.height;
      final radius = random.nextDouble() * 1.5;
      final opacity = random.nextDouble() * 0.7 + 0.1;

      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _CosmicPathPainter extends CustomPainter {
  final bool isLeftToRight;
  _CosmicPathPainter({required this.isLeftToRight});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF38BDF8).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final dashPaint = Paint()
      ..color = const Color(0xFF38BDF8).withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final path = Path();

    if (isLeftToRight) {
      path.moveTo(0, 0);
      path.quadraticBezierTo(size.width, size.height * 0.2, size.width, size.height);
    } else {
      path.moveTo(size.width, 0);
      path.quadraticBezierTo(0, size.height * 0.2, 0, size.height);
    }


    const dashWidth = 10.0;
    const dashSpace = 10.0;
    double distance = 0.0;
    for (PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        canvas.drawPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          dashPaint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}