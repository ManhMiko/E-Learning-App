import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/learning_stats_model.dart';
import '../providers/statistics_provider.dart';

class StatisticsDashboardScreen extends ConsumerWidget {
  const StatisticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final statsAsync = ref.watch(learningStatsProvider(user.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê học tập'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.go('/home'),
            tooltip: 'Trang chủ',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(learningStatsProvider(user.id));
        },
        child: statsAsync.when(
          data: (stats) => _buildContent(context, stats),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Lỗi: $e')),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, LearningStats stats) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(context, stats),
          const SizedBox(height: 24),
          _buildWeeklyChart(context, stats),
          const SizedBox(height: 24),
          _buildXpTrendChart(context, stats),
          const SizedBox(height: 24),
          _buildCourseProgressSection(context, stats),
          const SizedBox(height: 24),
          _buildQuizPerformanceSection(context, stats),
          const SizedBox(height: 24),
          _buildStudyInsights(context, stats),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, LearningStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tổng quan',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon: Icons.menu_book,
                value: '${stats.totalLessonsCompleted}',
                label: 'Bài học',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                icon: Icons.check_circle,
                value: '${stats.totalCoursesCompleted}',
                label: 'Hoàn thành',
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon: Icons.quiz,
                value: '${stats.totalQuizzesTaken}',
                label: 'Bài trắc nghiệm',
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                icon: Icons.star,
                value: '${stats.totalXpEarned}',
                label: 'XP tích lũy',
                color: AppColors.xpGold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon: Icons.timer,
                value: _formatStudyTime(stats.totalStudyMinutes),
                label: 'Thời gian học',
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                icon: Icons.local_fire_department,
                value: '${stats.currentStreak}',
                label: 'Streak ngày',
                color: AppColors.streakOrange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeeklyChart(BuildContext context, LearningStats stats) {
    final weeklyData = _getWeeklyData(stats.weeklyStudyMinutes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Thời gian học theo tuần',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${weeklyData.fold(0, (sum, v) => sum + v.toInt())} phút',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 220,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: weeklyData.every((e) => e == 0)
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bar_chart, size: 48, color: AppColors.textHint),
                      const SizedBox(height: 8),
                      Text('Chưa có dữ liệu', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: _getMaxY(weeklyData),
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            '${rod.toY.toInt()} phút',
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
                            return Text(
                              days[value.toInt()],
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            );
                          },
                          reservedSize: 28,
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              '${value.toInt()}p',
                              style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: _getMaxY(weeklyData) / 4,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: AppColors.divider,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(7, (index) {
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: weeklyData[index],
                            color: _getBarColor(weeklyData[index], _getMaxY(weeklyData)),
                            width: 24,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                            backDrawRodData: BackgroundBarChartRodData(
                              show: true,
                              toY: _getMaxY(weeklyData),
                              color: AppColors.divider.withValues(alpha: 0.3),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildXpTrendChart(BuildContext context, LearningStats stats) {
    final logs = stats.dailyStudyLogs;
    if (logs.isEmpty) {
      return const SizedBox.shrink();
    }

    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));

    final filteredLogs = logs
        .where((l) => l.date.isAfter(thirtyDaysAgo))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (filteredLogs.isEmpty) {
      return const SizedBox.shrink();
    }

    int cumulativeXp = 0;
    final spots = <FlSpot>[];

    for (int i = 0; i < filteredLogs.length; i++) {
      cumulativeXp += filteredLogs[i].xpEarned;
      spots.add(FlSpot(i.toDouble(), cumulativeXp.toDouble()));
    }

    if (spots.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Xu hướng XP tích lũy',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.xpGold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '+$cumulativeXp XP',
                style: const TextStyle(color: AppColors.xpGold, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '30 ngày gần nhất',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 16),
        Container(
          height: 220,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: _getXpMaxY(cumulativeXp) / 4,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: AppColors.divider,
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: _getBottomInterval(filteredLogs.length),
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= filteredLogs.length) {
                        return const SizedBox.shrink();
                      }
                      final date = filteredLogs[index].date;
                      return Text(
                        '${date.day}/${date.month}',
                        style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 45,
                    interval: _getXpMaxY(cumulativeXp) / 4,
                    getTitlesWidget: (value, meta) {
                      if (value == 0) return const SizedBox.shrink();
                      return Text(
                        '${value.toInt()}',
                        style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: (filteredLogs.length - 1).toDouble(),
              minY: 0,
              maxY: _getXpMaxY(cumulativeXp),
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      final index = spot.x.toInt();
                      final date = index < filteredLogs.length
                          ? filteredLogs[index].date
                          : DateTime.now();
                      return LineTooltipItem(
                        '${date.day}/${date.month}: ${spot.y.toInt()} XP',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                      );
                    }).toList();
                  },
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppColors.xpGold,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: spots.length <= 15,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: AppColors.xpGold,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.xpGold.withValues(alpha: 0.4),
                        AppColors.xpGold.withValues(alpha: 0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  double _getXpMaxY(int cumulativeXp) {
    if (cumulativeXp <= 0) return 100;
    final base = (cumulativeXp / 4).ceil() * 4;
    return base > 0 ? base * 1.2 : 100;
  }

  double _getBottomInterval(int length) {
    if (length <= 7) return 1;
    if (length <= 15) return 2;
    if (length <= 30) return 5;
    return 7;
  }

  Widget _buildCourseProgressSection(BuildContext context, LearningStats stats) {
    final totalCourses = stats.courseProgress.length;
    final completedCourses = stats.courseProgress.where((c) => c.isCompleted).length;
    final inProgressCourses = stats.courseProgress.where((c) => !c.isCompleted && c.completedLessons > 0).length;
    final notStarted = totalCourses - completedCourses - inProgressCourses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tiến độ khóa học',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: totalCourses == 0
              ? Center(
                  child: Column(
                    children: [
                      Icon(Icons.school_outlined, size: 48, color: AppColors.textHint),
                      const SizedBox(height: 8),
                      Text('Chưa có khóa học nào', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 50,
                          sections: [
                            if (completedCourses > 0)
                              PieChartSectionData(
                                value: completedCourses.toDouble(),
                                title: '$completedCourses',
                                color: AppColors.success,
                                radius: 50,
                                titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            if (inProgressCourses > 0)
                              PieChartSectionData(
                                value: inProgressCourses.toDouble(),
                                title: '$inProgressCourses',
                                color: AppColors.primary,
                                radius: 50,
                                titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            if (notStarted > 0)
                              PieChartSectionData(
                                value: notStarted.toDouble(),
                                title: '$notStarted',
                                color: AppColors.divider,
                                radius: 50,
                                titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _LegendItem(color: AppColors.success, label: 'Hoàn thành', count: completedCourses),
                        _LegendItem(color: AppColors.primary, label: 'Đang học', count: inProgressCourses),
                        _LegendItem(color: AppColors.divider, label: 'Chưa bắt đầu', count: notStarted),
                      ],
                    ),
                  ],
                ),
        ),
        if (stats.courseProgress.isNotEmpty) ...[
          const SizedBox(height: 16),
          ...stats.courseProgress.take(3).map((course) => _buildCourseProgressItem(context, course)),
        ],
      ],
    );
  }

  Widget _buildCourseProgressItem(BuildContext context, CourseProgress course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  course.courseName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${course.progressPercent.toStringAsFixed(0)}%',
                style: TextStyle(
                  color: course.isCompleted ? AppColors.success : AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: course.progressPercent / 100,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation(
                course.isCompleted ? AppColors.success : AppColors.primary,
              ),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${course.completedLessons}/${course.totalLessons} bài học',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizPerformanceSection(BuildContext context, LearningStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Kết quả bài trắc nghiệm',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'TB: ${stats.averageQuizScore.toStringAsFixed(0)}%',
                style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: stats.totalQuizzesTaken == 0
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.quiz_outlined, size: 48, color: AppColors.textHint),
                      const SizedBox(height: 8),
                      Text('Chưa có bài trắc nghiệm nào', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              : _buildScoreGauge(stats.averageQuizScore),
        ),
      ],
    );
  }

  Widget _buildScoreGauge(double avgScore) {
    final color = avgScore >= 80
        ? AppColors.success
        : avgScore >= 60
            ? AppColors.warning
            : AppColors.error;

    return Column(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: avgScore / 100,
                  strokeWidth: 12,
                  backgroundColor: AppColors.divider,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${avgScore.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    'Điểm TB',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _ScoreIndicator(label: 'Xuất sắc', threshold: 90, score: avgScore),
            _ScoreIndicator(label: 'Tốt', threshold: 70, score: avgScore),
            _ScoreIndicator(label: 'Trung bình', threshold: 50, score: avgScore),
          ],
        ),
      ],
    );
  }

  Widget _buildStudyInsights(BuildContext context, LearningStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nhận xét học tập',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.1),
                AppColors.info.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.insights, color: AppColors.primary),
                  const SizedBox(width: 8),
                  const Text(
                    'Phân tích của bạn',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ..._buildInsightsList(stats),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildInsightsList(LearningStats stats) {
    final insights = <Widget>[];

    if (stats.totalCoursesCompleted > 0) {
      insights.add(_InsightItem(
        icon: Icons.celebration,
        text: 'Bạn đã hoàn thành ${stats.totalCoursesCompleted} khóa học! Tiếp tục phát huy nhé!',
      ));
    }

    if (stats.currentStreak >= 7) {
      insights.add(_InsightItem(
        icon: Icons.local_fire_department,
        text: 'Streak ${stats.currentStreak} ngày! Bạn đang rất nỗ lực!',
      ));
    } else if (stats.currentStreak > 0) {
      insights.add(_InsightItem(
        icon: Icons.trending_up,
        text: 'Hãy giữ streak ${stats.currentStreak} ngày và cố gắng đạt 7 ngày nhé!',
      ));
    }

    if (stats.averageQuizScore >= 80) {
      insights.add(_InsightItem(
        icon: Icons.star,
        text: 'Kết quả bài trắc nghiệm rất tốt (${stats.averageQuizScore.toStringAsFixed(0)}%)!',
      ));
    } else if (stats.totalQuizzesTaken > 0 && stats.averageQuizScore < 60) {
      insights.add(_InsightItem(
        icon: Icons.school,
        text: 'Cần ôn tập thêm để cải thiện điểm trắc nghiệm.',
      ));
    }

    if (stats.totalStudyMinutes > 0) {
      final hours = stats.totalStudyMinutes ~/ 60;
      final minutes = stats.totalStudyMinutes % 60;
      final timeStr = hours > 0 ? '${hours}h ${minutes}p' : '$minutes phút';
      insights.add(_InsightItem(
        icon: Icons.timer,
        text: 'Tổng thời gian học: $timeStr. Hãy duy trì đều đặn!',
      ));
    }

    if (insights.isEmpty) {
      insights.add(_InsightItem(
        icon: Icons.school,
        text: 'Bắt đầu học ngay hôm nay để xem nhận xét của bạn!',
      ));
    }

    return insights;
  }

  List<double> _getWeeklyData(Map<String, int> weeklyStudyMinutes) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (index) {
      final day = monday.add(Duration(days: index));
      final key = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      return (weeklyStudyMinutes[key] ?? 0).toDouble();
    });
  }

  double _getMaxY(List<double> data) {
    final max = data.reduce((a, b) => a > b ? a : b);
    return max > 0 ? max * 1.2 : 60;
  }

  Color _getBarColor(double value, double maxY) {
    if (maxY == 0) return AppColors.primary;
    final ratio = value / maxY;
    if (ratio >= 0.7) return AppColors.success;
    if (ratio >= 0.4) return AppColors.primary;
    if (value > 0) return AppColors.warning;
    return AppColors.divider;
  }

  String _formatStudyTime(int minutes) {
    if (minutes < 60) return '${minutes}p';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours}h${mins > 0 ? '${mins}p' : ''}';
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;

  const _LegendItem({required this.color, required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 4),
        Text('$label ($count)', style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _InsightItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InsightItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreIndicator extends StatelessWidget {
  final String label;
  final double threshold;
  final double score;

  const _ScoreIndicator({required this.label, required this.threshold, required this.score});

  @override
  Widget build(BuildContext context) {
    final isActive = score >= threshold;
    return Column(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.success : AppColors.divider,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isActive ? AppColors.success : AppColors.textHint,
          ),
        ),
      ],
    );
  }
}
