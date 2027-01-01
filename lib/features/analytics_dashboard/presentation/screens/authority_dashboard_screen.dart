import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../passenger/data/repositories/passenger_repository.dart';
import '../../../../shared_widgets/app_logo.dart';

class AuthorityDashboardScreen extends StatefulWidget {
  const AuthorityDashboardScreen({super.key});

  @override
  State<AuthorityDashboardScreen> createState() =>
      _AuthorityDashboardScreenState();
}

class _AuthorityDashboardScreenState extends State<AuthorityDashboardScreen> {
  int _selectedNavIndex = 6; // Default active tab: AI Predictions
  static const double _compactWidth = 900;

  String _selectedFilter = 'All';
  String _searchQuery = '';
  String _selectedAnalyticsPeriod = 'Weekly';
  String _selectedReportFilter = 'All';
  final TextEditingController _searchController = TextEditingController();

  late final List<_BusModel> _buses = [
    _BusModel(
        id: 'B177',
        route: 'City Center → Airport',
        driver: 'Rahul Kumar',
        occupancyPercent:
            PassengerRepository().getBusById('Bus 177').occupancyPercent,
        status: 'On Time'),
    _BusModel(
        id: 'B203',
        route: 'University → Downtown',
        driver: 'Priya Singh',
        occupancyPercent: 78,
        status: 'On Time'),
    _BusModel(
        id: 'B101',
        route: 'Mall → Station',
        driver: 'Amit Sharma',
        occupancyPercent: 22,
        status: 'On Time'),
    _BusModel(
        id: 'B342',
        route: 'Station → University',
        driver: 'Neha Patel',
        occupancyPercent: 91,
        status: 'Delayed'),
    _BusModel(
        id: 'B215',
        route: 'Hospital → Beach',
        driver: 'Ravi Kumar',
        occupancyPercent: 35,
        status: 'On Time'),
    _BusModel(
        id: 'B087',
        route: 'Market → Airport',
        driver: 'Sanjay Rao',
        occupancyPercent: 65,
        status: 'On Time'),
    _BusModel(
        id: 'B412',
        route: 'Depot → Central',
        driver: 'Meera Singh',
        occupancyPercent: 88,
        status: 'Delayed'),
    _BusModel(
        id: 'B056',
        route: 'North → South',
        driver: 'Vijay Kumar',
        occupancyPercent: 12,
        status: 'Breakdown'),
  ];

  final List<_ReportItemModel> _reports = [
    _ReportItemModel(
      type: 'Traffic',
      busId: 'B342',
      location: 'MG Road',
      timeAgo: '10 min ago',
      status: 'Active',
      flagColorType: 'orange',
    ),
    _ReportItemModel(
      type: 'Bus Breakdown',
      busId: 'B056',
      location: 'Ring Road Jn',
      timeAgo: '25 min ago',
      status: 'Reviewing',
      flagColorType: 'red',
    ),
    _ReportItemModel(
      type: 'Crowded Bus',
      busId: 'B203',
      location: 'FC Road',
      timeAgo: '1 hr ago',
      status: 'Resolved',
      flagColorType: 'green',
    ),
    _ReportItemModel(
      type: 'Road Closure',
      busId: null,
      location: 'JM Road',
      timeAgo: '2 hrs ago',
      status: 'Active',
      flagColorType: 'red',
    ),
    _ReportItemModel(
      type: 'Unsafe Driving',
      busId: 'B177',
      location: 'Airport Rd',
      timeAgo: '3 hrs ago',
      status: 'Resolved',
      flagColorType: 'green',
    ),
  ];

  List<_BusModel> get _filteredBuses {
    return _buses.where((bus) {
      if (_selectedFilter == 'On Time' && bus.status != 'On Time') return false;
      if (_selectedFilter == 'Delayed' && bus.status != 'Delayed') return false;
      if (_selectedFilter == 'Breakdown' && bus.status != 'Breakdown') return false;

      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesId = bus.id.toLowerCase().contains(query);
        final matchesRoute = bus.route.toLowerCase().contains(query);
        final matchesDriver = bus.driver.toLowerCase().contains(query);
        return matchesId || matchesRoute || matchesDriver;
      }
      return true;
    }).toList();
  }

  List<_ReportItemModel> get _filteredReports {
    return _reports.where((report) {
      if (_selectedReportFilter == 'Active' && report.status == 'Resolved') return false;
      if (_selectedReportFilter == 'Resolved' && report.status != 'Resolved') return false;
      return true;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < _compactWidth;

    return Scaffold(
      backgroundColor: AppColors.night, // Dark ambient outer theme
      drawer: isCompact
          ? Drawer(
              width: 240,
              backgroundColor: AppColors.night,
              child: SafeArea(child: _buildSidebar(closeOnSelect: true)),
            )
          : null,
      body: SafeArea(
          child: Column(
        children: [
          // Top Navigation Bar
          _buildTopBar(isCompact: isCompact),

          // Main Container (Sidebar + Dynamic Content)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Sidebar Navigation
                if (!isCompact) _buildSidebar(),

                // Active View Content
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    child: _buildMainContentBody(),
                  ),
                ),
              ],
            ),
          ),
        ],
      )),
    );
  }

  // Top Navigation Bar
  Widget _buildTopBar({required bool isCompact}) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppColors.night,
        border: Border(
          bottom: BorderSide(color: AppColors.nightSurface, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (isCompact)
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.white),
                tooltip: 'Open menu',
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),

          // Back to Hub Button
          InkWell(
            onTap: () => Navigator.pushReplacementNamed(context, '/'),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.arrow_back_rounded, color: Colors.white, size: 15),
                  SizedBox(width: 6),
                  Text(
                    'Back to Hub',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // System Operational Badge & Avatar
          Row(
            children: [
              if (!isCompact) Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: AppColors.success, size: 8),
                    SizedBox(width: 8),
                    Text(
                      'All systems operational',
                      style: TextStyle(
                        color: AppColors.success,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 16),

              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textMuted, size: 22),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('5 active alert notifications.'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
              ),

              const SizedBox(width: 8),

              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(Icons.person_outline_rounded, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Left Dark Navigation Sidebar
  Widget _buildSidebar({bool closeOnSelect = false}) {
    return Material(
      color: AppColors.night,
      child: SizedBox(
          width: 240,
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Logo Branding
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                AppLogo(size: 38, borderRadius: 10),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SyncRide',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Authority Dashboard',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Menu items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              children: [
                _buildNavItem(0, Icons.grid_view_rounded, 'Dashboard', closeOnSelect: closeOnSelect),
                _buildNavItem(1, Icons.directions_bus_outlined, 'Live Buses', badgeCount: _buses.length, closeOnSelect: closeOnSelect),
                _buildNavItem(2, Icons.show_chart_rounded, 'Analytics', closeOnSelect: closeOnSelect),
                _buildNavItem(3, Icons.insert_drive_file_outlined, 'Reports', badgeCount: _reports.length, closeOnSelect: closeOnSelect),
                _buildNavItem(4, Icons.alt_route_rounded, 'Routes', closeOnSelect: closeOnSelect),
                _buildNavItem(5, Icons.badge_outlined, 'Drivers', closeOnSelect: closeOnSelect),
                _buildNavItem(6, Icons.psychology_outlined, 'AI Predictions', closeOnSelect: closeOnSelect),
                _buildNavItem(7, Icons.settings_outlined, 'Settings', closeOnSelect: closeOnSelect),
              ],
            ),
          ),

          // Admin User Card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(Icons.person_outline_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          'Transport Authority',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String title, {int? badgeCount, bool closeOnSelect = false}) {
    final isSelected = _selectedNavIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        tileColor: isSelected ? AppColors.primary : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () {
          setState(() {
            _selectedNavIndex = index;
          });
          if (closeOnSelect) Navigator.pop(context);
        },
        leading: Icon(
          icon,
          color: isSelected ? Colors.white : AppColors.textMuted,
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textMuted,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13.5,
          ),
        ),
        trailing: badgeCount != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white.withValues(alpha: 0.2) : AppColors.danger,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildMainContentBody() {
    switch (_selectedNavIndex) {
      case 1:
        return _buildLiveBusesView();
      case 2:
        return _buildAnalyticsView();
      case 3:
        return _buildReportsView();
      case 4:
        return _buildRoutesView();
      case 5:
        return _buildDriversView();
      case 6:
        return _buildAIPredictionsView();
      case 7:
        return _buildSettingsView();
      case 0:
      default:
        return _buildOperationsDashboardView();
    }
  }

  // --------------------------------------------------------------------------
  // TAB 0: OPERATIONS DASHBOARD VIEW
  // --------------------------------------------------------------------------
  Widget _buildOperationsDashboardView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResponsiveHeader(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Operations Dashboard',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Wed, July 9, 2026 · Live data',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Dashboard report exported to CSV/PDF.'),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.divider),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.file_download_outlined, color: AppColors.textSecondary, size: 18),
                    label: const Text(
                      'Export',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Refreshed live transit data!'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text(
                      'Refresh',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 28),
          _buildKPICardsGrid(),
          const SizedBox(height: 24),
          _buildWideAndNarrow(_buildDailyPassengersChartCard(), _buildFleetStatusDonutCard()),
          const SizedBox(height: 24),
          _buildWideAndNarrow(_buildLiveFleetMapCard(), _buildActiveAlertsCard()),
        ],
      ),
    );
  }

  /// A wide card beside a narrow one, stacked when there is little room.
  Widget _buildWideAndNarrow(Widget wide, Widget narrow) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [wide, const SizedBox(height: 24), narrow],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 7, child: wide),
            const SizedBox(width: 24),
            Expanded(flex: 4, child: narrow),
          ],
        );
      },
    );
  }

  Widget _buildKPICardsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmall = constraints.maxWidth < 900;
        final cardWidth = isSmall ? (constraints.maxWidth - 16) / 2 : (constraints.maxWidth - 48) / 4;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildKPICard('Active Fleet', '42 / 48', '+4 from yesterday', Icons.directions_bus_rounded, AppColors.primary, AppColors.primaryTint),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildKPICard('Daily Passengers', '24,890', '+12% vs last week', Icons.people_alt_rounded, AppColors.success, AppColors.successTint),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildKPICard('On-Time Rate', '94.2%', '+1.8% efficiency', Icons.timer_outlined, AppColors.teal, AppColors.primaryTint),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildKPICard('Active Delays', '3 routes', '2 buses maintenance', Icons.warning_amber_rounded, AppColors.warningText, AppColors.warningTint),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKPICard(String label, String value, String subtext, IconData icon, Color iconColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary))),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(subtext, style: TextStyle(fontSize: 12, color: iconColor, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDailyPassengersChartCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResponsiveHeader(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Daily Passengers Trend', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  SizedBox(height: 2),
                  Text('Ridership over the last 7 days', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(12)),
                child: const Text('Live Feed', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: CustomPaint(
              size: Size.infinite,
              painter: _DailyPassengersChartPainter(),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mon', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              Text('Tue', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              Text('Wed', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              Text('Thu', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              Text('Fri', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              Text('Sat', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              Text('Sun', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFleetStatusDonutCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Fleet Status Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 140,
              height: 140,
              child: CustomPaint(
                painter: _FleetStatusDonutPainter(),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('48', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      Text('Total Fleet', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildDonutLegendRow('On Time (38)', AppColors.success),
          const SizedBox(height: 8),
          _buildDonutLegendRow('Delayed (5)', AppColors.warning),
          const SizedBox(height: 8),
          _buildDonutLegendRow('Breakdown (2)', AppColors.danger),
          const SizedBox(height: 8),
          _buildDonutLegendRow('Depot Idle (3)', AppColors.textMuted),
        ],
      ),
    );
  }

  Widget _buildDonutLegendRow(String label, Color color) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildLiveFleetMapCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ResponsiveHeader(
            children: [
              Text('Live GPS Fleet Map', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              Text('City Sector 1 - 4', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  CustomPaint(size: Size.infinite, painter: _MapGridPainter()),
                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map_rounded, size: 40, color: AppColors.textMuted),
                        SizedBox(height: 8),
                        Text('Real-time GPS Tracking Radar Active', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary, fontSize: 13)),
                        Text('42 buses broadcasting location telemetry', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                      ],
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

  Widget _buildActiveAlertsCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Active Dispatch Alerts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          _buildAlertItem('Bus B342 Delayed', 'MG Road traffic congestion (+12m)', AppColors.warningTint, AppColors.warningText),
          const SizedBox(height: 10),
          _buildAlertItem('Bus B056 Engine Check', 'Ring Road Jn breakdown reported', AppColors.dangerTint, AppColors.danger),
          const SizedBox(height: 10),
          _buildAlertItem('Route 177 Peak Demand', '91% occupancy reached at 5:00 PM', AppColors.primaryTint, AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildAlertItem(String title, String desc, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: textCol, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: textCol)),
                Text(desc, style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // TAB 1: LIVE BUSES VIEW
  // --------------------------------------------------------------------------
  Widget _buildLiveBusesView() {
    final filtered = _filteredBuses;
    final totalCount = _buses.length;
    final delayedCount = _buses.where((b) => b.status == 'Delayed').length;
    final breakdownCount = _buses.where((b) => b.status == 'Breakdown').length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResponsiveHeader(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Live Buses',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalCount buses tracked in real-time',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _showAddBusDialog,
                icon: const Icon(Icons.add, size: 18, color: Colors.white),
                label: const Text(
                  'Add Bus',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 12,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildFilterPill('All ($totalCount)', 'All'),
                  _buildFilterPill('On Time', 'On Time'),
                  _buildFilterPill('Delayed ($delayedCount)', 'Delayed'),
                  _buildFilterPill('Breakdown ($breakdownCount)', 'Breakdown'),
                ],
              ),
              Container(
                width: 250,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Search bus...',
                    hintStyle: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    prefixIcon: Icon(Icons.search_rounded, color: AppColors.textMuted, size: 18),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.track),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _ScrollableTable(
                  child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    color: AppColors.background,
                    child: const Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            'BUS ID',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'ROUTE',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'DRIVER',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'OCCUPANCY',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'STATUS',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 110,
                          child: Text(
                            'ACTIONS',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.track),
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(40.0),
                      child: Center(
                        child: Text(
                          'No buses match your filter or search criteria',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1, color: AppColors.track),
                      itemBuilder: (context, index) {
                        final bus = filtered[index];
                        return _buildBusTableRow(bus);
                      },
                    ),
                ],
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusTableRow(_BusModel bus) {
    Color occColor;
    if (bus.occupancyPercent > 70) {
      occColor = AppColors.danger;
    } else if (bus.occupancyPercent >= 40) {
      occColor = AppColors.warningText;
    } else {
      occColor = AppColors.success;
    }

    Color statusBgColor;
    Color statusTextColor;
    if (bus.status == 'Delayed') {
      statusBgColor = AppColors.warningTint;
      statusTextColor = AppColors.warningText;
    } else if (bus.status == 'Breakdown') {
      statusBgColor = AppColors.dangerTint;
      statusTextColor = AppColors.dangerText;
    } else {
      statusBgColor = AppColors.successTint;
      statusTextColor = AppColors.successText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    color: AppColors.primary,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  bus.id,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              bus.route,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              bus.driver,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.track,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (bus.occupancyPercent / 100).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: occColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${bus.occupancyPercent}%',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: occColor,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  bus.status,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: statusTextColor,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 110,
            child: Row(
              children: [
                InkWell(
                  onTap: () => _showViewBusModal(bus),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.remove_red_eye_outlined,
                      color: AppColors.primary,
                      size: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => _showEditBusDialog(bus),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.successTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.success,
                      size: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () => _showDeleteBusDialog(bus),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: AppColors.dangerTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.danger,
                      size: 15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, String value) {
    final isSelected = _selectedFilter == value;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = value;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? null : Border.all(color: AppColors.divider),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  void _showAddBusDialog() {
    final idController = TextEditingController(text: 'B${100 + _buses.length * 12}');
    final routeController = TextEditingController();
    final driverController = TextEditingController();
    final occController = TextEditingController(text: '45');
    String selectedStatus = 'On Time';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.directions_bus_rounded, color: AppColors.primary),
                SizedBox(width: 10),
                Text('Add New Bus', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: idController,
                    decoration: const InputDecoration(labelText: 'Bus ID (e.g. B105)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: routeController,
                    decoration: const InputDecoration(labelText: 'Route (e.g. Station → Airport)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: driverController,
                    decoration: const InputDecoration(labelText: 'Driver Name', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: occController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Occupancy % (0 - 100)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'On Time', child: Text('On Time')),
                      DropdownMenuItem(value: 'Delayed', child: Text('Delayed')),
                      DropdownMenuItem(value: 'Breakdown', child: Text('Breakdown')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedStatus = val);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  if (routeController.text.isEmpty || driverController.text.isEmpty) {
                    return;
                  }
                  final newBus = _BusModel(
                    id: idController.text.trim(),
                    route: routeController.text.trim(),
                    driver: driverController.text.trim(),
                    occupancyPercent: int.tryParse(occController.text) ?? 45,
                    status: selectedStatus,
                  );
                  setState(() {
                    _buses.add(newBus);
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Bus ${newBus.id} added to live fleet tracking!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Add Bus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showViewBusModal(_BusModel bus) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.directions_bus_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bus Telemetry ${bus.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                Text(bus.route, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTelemetryTile(Icons.person, 'Driver', bus.driver),
            _buildTelemetryTile(Icons.pie_chart_outline, 'Live Occupancy', '${bus.occupancyPercent}% capacity'),
            _buildTelemetryTile(Icons.speed, 'Current Speed', '42 km/h (GPS signal active)'),
            _buildTelemetryTile(Icons.alt_route, 'Current Status', bus.status),
            _buildTelemetryTile(Icons.local_gas_station_outlined, 'Fuel Level', '84% remaining'),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          Text(value, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  void _showEditBusDialog(_BusModel bus) {
    final routeController = TextEditingController(text: bus.route);
    final driverController = TextEditingController(text: bus.driver);
    final occController = TextEditingController(text: bus.occupancyPercent.toString());
    String selectedStatus = bus.status;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Edit Bus ${bus.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: routeController,
                    decoration: const InputDecoration(labelText: 'Route', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: driverController,
                    decoration: const InputDecoration(labelText: 'Driver Name', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: occController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Occupancy %', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'On Time', child: Text('On Time')),
                      DropdownMenuItem(value: 'Delayed', child: Text('Delayed')),
                      DropdownMenuItem(value: 'Breakdown', child: Text('Breakdown')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedStatus = val);
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () {
                  setState(() {
                    bus.route = routeController.text.trim();
                    bus.driver = driverController.text.trim();
                    bus.occupancyPercent = int.tryParse(occController.text) ?? bus.occupancyPercent;
                    bus.status = selectedStatus;
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Bus ${bus.id} details updated!'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                child: const Text('Save Changes', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteBusDialog(_BusModel bus) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Remove Bus ${bus.id}?', style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to remove Bus ${bus.id} (${bus.route}) from active tracking fleet?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              setState(() {
                _buses.remove(bus);
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Bus ${bus.id} removed from fleet.'),
                  backgroundColor: AppColors.danger,
                ),
              );
            },
            child: const Text('Remove Bus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // TAB 2: ANALYTICS VIEW
  // --------------------------------------------------------------------------
  Widget _buildAnalyticsView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResponsiveHeader(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analytics',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Transportation insights & trends',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildAnalyticsPeriodPill('Daily'),
                    _buildAnalyticsPeriodPill('Weekly'),
                    _buildAnalyticsPeriodPill('Monthly'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    _buildHourlyPassengerCard(),
                    const SizedBox(height: 24),
                    _buildRevenueTrendCard(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildHourlyPassengerCard()),
                  const SizedBox(width: 24),
                  Expanded(child: _buildRevenueTrendCard()),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          _buildCongestionHeatmapCard(),
          const SizedBox(height: 24),
          _buildTopRoutesCard(),
        ],
      ),
    );
  }

  Widget _buildAnalyticsPeriodPill(String period) {
    final isSelected = _selectedAnalyticsPeriod == period;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedAnalyticsPeriod = period;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          period,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildHourlyPassengerCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hourly Passenger Distribution',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Peak hours: 8AM & 5PM',
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 160,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('10k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('8k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('5k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('3k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('0k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 160,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _HourlyPassengerChartPainter(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('6AM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('8AM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('10AM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('12PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('2PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('4PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('6PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('8PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueTrendCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Revenue Trend',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            '6-month revenue growth (LKR)',
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 160,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('260k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('195k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('130k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('65k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('0k', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 160,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _RevenueTrendChartPainter(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Feb', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('Mar', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('Apr', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('May', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('Jun', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('Jul', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCongestionHeatmapCard() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final List<List<int>> matrix = [
      [3, 3, 3, 3, 3, 3, 3],
      [2, 2, 2, 2, 2, 2, 2],
      [2, 2, 2, 2, 2, 2, 2],
      [3, 2, 3, 2, 3, 3, 1],
      [0, 1, 0, 1, 0, 1, 1],
      [2, 2, 2, 3, 2, 2, 2],
      [2, 2, 2, 2, 2, 2, 2],
      [1, 1, 1, 1, 1, 1, 1],
      [1, 1, 1, 1, 1, 1, 1],
      [1, 1, 1, 1, 1, 1, 1],
      [2, 3, 3, 2, 2, 3, 3],
      [2, 2, 2, 2, 2, 2, 2],
      [2, 2, 2, 2, 2, 2, 2],
    ];

    Color getShadeColor(int level) {
      switch (level) {
        case 0:
          return AppColors.primaryTint;
        case 1:
          return AppColors.aqua;
        case 2:
          return AppColors.teal;
        case 3:
        default:
          return AppColors.primary;
      }
    }

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Congestion Heatmap',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Passenger density across routes — darker = higher density',
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: days.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Column(
            children: List.generate(matrix.length, (rowIndex) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6.0),
                child: Row(
                  children: List.generate(7, (colIndex) {
                    final shade = matrix[rowIndex][colIndex];
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 16,
                        decoration: BoxDecoration(
                          color: getShadeColor(shade),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text('Low', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              const SizedBox(width: 8),
              Container(width: 14, height: 14, decoration: BoxDecoration(color: getShadeColor(0), borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 4),
              Container(width: 14, height: 14, decoration: BoxDecoration(color: getShadeColor(1), borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 4),
              Container(width: 14, height: 14, decoration: BoxDecoration(color: getShadeColor(2), borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 4),
              Container(width: 14, height: 14, decoration: BoxDecoration(color: getShadeColor(3), borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 8),
              const Text('High', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopRoutesCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Routes by Ridership',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          _buildRouteProgressRow(
            routeName: 'City Center → Airport',
            countStr: '12,480',
            barColor: AppColors.primary,
            factor: 0.85,
          ),
          const SizedBox(height: 16),
          _buildRouteProgressRow(
            routeName: 'University → Downtown',
            countStr: '9,240',
            barColor: AppColors.aqua,
            factor: 0.65,
          ),
          const SizedBox(height: 16),
          _buildRouteProgressRow(
            routeName: 'Mall → Station',
            countStr: '7,820',
            barColor: AppColors.success,
            factor: 0.50,
          ),
          const SizedBox(height: 16),
          _buildRouteProgressRow(
            routeName: 'Hospital → Beach',
            countStr: '5,430',
            barColor: AppColors.warning,
            factor: 0.35,
          ),
        ],
      ),
    );
  }

  Widget _buildRouteProgressRow({
    required String routeName,
    required String countStr,
    required Color barColor,
    required double factor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            routeName,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.track,
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: factor,
              child: Container(
                decoration: BoxDecoration(
                  color: barColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        SizedBox(
          width: 60,
          child: Text(
            countStr,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------------------
  // TAB 3: REPORTS VIEW
  // --------------------------------------------------------------------------
  Widget _buildReportsView() {
    final filtered = _filteredReports;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reports',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Community reports & maintenance',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _ResponsiveCards(
            children: [
              _buildReportMetricCard(
                  value: '14',
                  valueColor: AppColors.warningText,
                  label: 'Open Reports',
              ),
              _buildReportMetricCard(
                  value: '8',
                  valueColor: AppColors.success,
                  label: 'Resolved Today',
              ),
              _buildReportMetricCard(
                  value: '3',
                  valueColor: AppColors.danger,
                  label: 'Critical',
              ),
              _buildReportMetricCard(
                  value: '12 min',
                  valueColor: AppColors.primary,
                  label: 'Avg Response',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.track),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ResponsiveHeader(
                  children: [
                    const Text(
                      'Community Reports',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildReportFilterPill('All'),
                        const SizedBox(width: 8),
                        _buildReportFilterPill('Active'),
                        const SizedBox(width: 8),
                        _buildReportFilterPill('Resolved'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        'No community reports match this filter.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1, color: AppColors.background),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _buildReportRowItem(item);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportMetricCard({
    required String value,
    required Color valueColor,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportFilterPill(String filter) {
    final isSelected = _selectedReportFilter == filter;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedReportFilter = filter;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          filter,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildReportRowItem(_ReportItemModel item) {
    Color flagBg;
    Color flagIconColor;
    if (item.flagColorType == 'red') {
      flagBg = AppColors.dangerTint;
      flagIconColor = AppColors.danger;
    } else if (item.flagColorType == 'green') {
      flagBg = AppColors.successTint;
      flagIconColor = AppColors.success;
    } else {
      flagBg = AppColors.warningTint;
      flagIconColor = AppColors.warning;
    }

    Color statusBg;
    Color statusText;
    if (item.status == 'Reviewing') {
      statusBg = AppColors.primaryTint;
      statusText = AppColors.primary;
    } else if (item.status == 'Resolved') {
      statusBg = AppColors.successTint;
      statusText = AppColors.successText;
    } else {
      statusBg = AppColors.warningTint;
      statusText = AppColors.warningText;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: flagBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.outlined_flag_rounded,
              color: flagIconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.type,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (item.busId != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTint,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.busId!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${item.location} · ${item.timeAgo}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              item.status,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: statusText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textMuted, size: 20),
            onSelected: (action) {
              setState(() {
                if (action == 'resolve') {
                  item.status = 'Resolved';
                  item.flagColorType = 'green';
                } else if (action == 'active') {
                  item.status = 'Active';
                  item.flagColorType = 'orange';
                } else if (action == 'delete') {
                  _reports.remove(item);
                }
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Report "${item.type}" updated.'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'resolve',
                child: Text('Mark as Resolved'),
              ),
              const PopupMenuItem(
                value: 'active',
                child: Text('Mark as Active'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete Report', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // TAB 4: ROUTES VIEW
  // --------------------------------------------------------------------------
  Widget _buildRoutesView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResponsiveHeader(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Route Management', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  SizedBox(height: 4),
                  Text('City routes, stop frequency and live allocations', style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('New Route Creation Wizard Opened'), backgroundColor: AppColors.primary),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                label: const Text('Add Route', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _ResponsiveCards(
            children: [
              _buildRouteMetricCard('24', 'Total City Routes', AppColors.primary),
              _buildRouteMetricCard('186', 'Active Transit Stops', AppColors.success),
              _buildRouteMetricCard('342 km', 'Covered Network', AppColors.teal),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.track),
            ),
            child: _ScrollableTable(
                child: ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildRouteRow('Route 177', 'City Center → Airport', '14 Stops', '4 Buses', '15 min freq', 'Active', AppColors.success),
                const Divider(height: 1, color: AppColors.track),
                _buildRouteRow('Route 203', 'University → Downtown', '18 Stops', '6 Buses', '10 min freq', 'Active', AppColors.success),
                const Divider(height: 1, color: AppColors.track),
                _buildRouteRow('Route 101', 'Mall → Station', '10 Stops', '3 Buses', '20 min freq', 'Active', AppColors.success),
                const Divider(height: 1, color: AppColors.track),
                _buildRouteRow('Route 342', 'Station → University', '22 Stops', '5 Buses', '12 min freq', 'High Demand', AppColors.warningText),
                const Divider(height: 1, color: AppColors.track),
                _buildRouteRow('Route 056', 'North → South', '16 Stops', '2 Buses', '30 min freq', 'Maintenance', AppColors.danger),
              ],
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteMetricCard(String val, String lbl, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.track)),
      child: Column(
        children: [
          Text(val, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(lbl, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildRouteRow(String code, String name, String stops, String buses, String freq, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: AppColors.primaryTint, borderRadius: BorderRadius.circular(8)),
            child: Text(code, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
          ),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary))),
          Expanded(flex: 2, child: Text(stops, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
          Expanded(flex: 2, child: Text(buses, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
          Expanded(flex: 2, child: Text(freq, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // TAB 5: DRIVERS VIEW
  // --------------------------------------------------------------------------
  Widget _buildDriversView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResponsiveHeader(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Driver & Conductor Roster', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                  SizedBox(height: 4),
                  Text('Duty allocation, shift roster and safety ratings', style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Staff Registration Form Opened'), backgroundColor: AppColors.primary),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                label: const Text('Add Staff', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _ResponsiveCards(
            children: [
              _buildRouteMetricCard('64', 'Total Active Personnel', AppColors.primary),
              _buildRouteMetricCard('42', 'Currently On Duty', AppColors.success),
              _buildRouteMetricCard('12', 'Shift Break / Off', AppColors.warningText),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.track)),
            child: _ScrollableTable(
                child: ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildDriverRow('Rahul Kumar', 'Conductor', 'Bus B177', '6 AM - 2 PM', '4.9 ★', 'On Duty', AppColors.success),
                const Divider(height: 1, color: AppColors.track),
                _buildDriverRow('Priya Singh', 'Driver', 'Bus B203', '6 AM - 2 PM', '4.8 ★', 'On Duty', AppColors.success),
                const Divider(height: 1, color: AppColors.track),
                _buildDriverRow('Amit Sharma', 'Conductor', 'Bus B101', '2 PM - 10 PM', '4.7 ★', 'On Duty', AppColors.success),
                const Divider(height: 1, color: AppColors.track),
                _buildDriverRow('Neha Patel', 'Driver', 'Bus B342', '6 AM - 2 PM', '4.9 ★', 'On Duty', AppColors.success),
                const Divider(height: 1, color: AppColors.track),
                _buildDriverRow('Vikram Singh', 'Driver', 'Bus B056', '10 AM - 6 PM', '4.6 ★', 'On Break', AppColors.warningText),
              ],
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverRow(String name, String role, String bus, String shift, String rating, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            child: Text(name[0], style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 14),
          Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)), Text(role, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))])),
          Expanded(flex: 2, child: Text(bus, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500))),
          Expanded(flex: 2, child: Text(shift, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13))),
          Expanded(flex: 2, child: Text(rating, style: const TextStyle(color: AppColors.warningText, fontWeight: FontWeight.bold, fontSize: 13))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // TAB 6: AI PREDICTIONS VIEW
  // --------------------------------------------------------------------------
  Widget _buildAIPredictionsView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ResponsiveHeader(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Prediction Dashboard',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Real-time intelligence & demand forecasting',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaryTint),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'AI Model: Active · 94.2% accuracy',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _ResponsiveCards(
            children: [
              _buildAIPredictionCard(
                  icon: Icons.trending_up_rounded,
                  iconBgColor: AppColors.dangerTint,
                  iconColor: AppColors.danger,
                  cornerColor: AppColors.dangerTint.withValues(alpha: 0.5),
                  value: '88%',
                  label: 'Predicted Peak Occupancy',
                  footerText: 'Expected at 5:30 PM',
                  footerColor: AppColors.warningText,
              ),
              _buildAIPredictionCard(
                  icon: Icons.access_time_rounded,
                  iconBgColor: AppColors.warningTint,
                  iconColor: AppColors.warningText,
                  cornerColor: AppColors.warningTint.withValues(alpha: 0.5),
                  value: '14 buses',
                  label: 'Expected Delays',
                  footerText: 'In next 2 hours',
                  footerColor: AppColors.warningText,
              ),
              _buildAIPredictionCard(
                  icon: Icons.add_rounded,
                  iconBgColor: AppColors.primaryTint,
                  iconColor: AppColors.primary,
                  cornerColor: AppColors.primaryTint.withValues(alpha: 0.5),
                  value: '6 buses',
                  label: 'Recommended Additions',
                  footerText: 'Deploy by 4 PM',
                  footerColor: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildDemandForecastCard(),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    _buildAIInsightsCard(),
                    const SizedBox(height: 24),
                    _buildWeatherImpactCard(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildAIInsightsCard()),
                  const SizedBox(width: 24),
                  Expanded(child: _buildWeatherImpactCard()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAIPredictionCard({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required Color cornerColor,
    required String value,
    required String label,
    required String footerText,
    required Color footerColor,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: cornerColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(height: 18),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  footerText,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: footerColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemandForecastCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ResponsiveHeader(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Demand Forecast vs Actual',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Today — predicted (dashed) vs actual (solid)',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(Icons.horizontal_rule_rounded, color: AppColors.primary, size: 20),
                      SizedBox(width: 4),
                      Text('Actual', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                  SizedBox(width: 16),
                  Row(
                    children: [
                      Icon(Icons.more_horiz_rounded, color: AppColors.warning, size: 20),
                      SizedBox(width: 4),
                      Text('Predicted', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 180,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('100%', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('75%', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('50%', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('25%', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    Text('0%', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 180,
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _DemandForecastPainter(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('10AM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('11AM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('12PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('1PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('2PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('3PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('4PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        Text('5PM', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsightsCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AI Insights',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          _buildAIInsightTile(
            bgColor: AppColors.primaryTint,
            borderColor: AppColors.primaryTint,
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.primary,
            text: 'Increase frequency on Route 177 — demand spike predicted',
          ),
          const SizedBox(height: 12),
          _buildAIInsightTile(
            bgColor: AppColors.successTint,
            borderColor: AppColors.successTint,
            icon: Icons.directions_bus_outlined,
            iconColor: AppColors.successText,
            text: 'Deploy 3 additional buses before 4:30 PM peak',
          ),
          const SizedBox(height: 12),
          _buildAIInsightTile(
            bgColor: AppColors.primaryTint,
            borderColor: AppColors.divider,
            icon: Icons.water_drop_outlined,
            iconColor: AppColors.teal,
            text: 'Rain impact: expect 15% slower ETAs on outer routes',
          ),
          const SizedBox(height: 12),
          _buildAIInsightTile(
            bgColor: AppColors.warningTint,
            borderColor: AppColors.warningTint,
            icon: Icons.alt_route_rounded,
            iconColor: AppColors.warningText,
            text: 'Route 342 needs alternate path — persistent congestion',
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsightTile({
    required Color bgColor,
    required Color borderColor,
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherImpactCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.track),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weather Impact Analysis',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryTint),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.water_drop_outlined, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 14),
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rain Forecast',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '70% chance · 2:00 PM - 6:00 PM',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildWeatherMetricRow('Expected ETA Delay', '+8 min avg', AppColors.warningText),
          const SizedBox(height: 14),
          _buildWeatherMetricRow('Demand Increase', '+23%', AppColors.primary),
          const SizedBox(height: 14),
          _buildWeatherMetricRow('Routes Affected', '14 routes', AppColors.danger),
          const SizedBox(height: 14),
          _buildWeatherMetricRow('Recommended Action', 'Pre-deploy buses', AppColors.successText),
        ],
      ),
    );
  }

  Widget _buildWeatherMetricRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
            child: Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        )),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------------------
  // TAB 7: SETTINGS VIEW
  // --------------------------------------------------------------------------
  Widget _buildSettingsView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Authority Settings', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('System parameters, GPS sync rate and notification alerts', style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.track)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Telemetry & GPS Sync', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 16),
                _buildSettingToggleTile('Real-time GPS Fleet Telemetry', 'Sync bus positions every 5 seconds', true),
                const Divider(height: 24),
                _buildSettingToggleTile('AI Overcrowding Auto-Dispatch Alerts', 'Notify when route demand exceeds 80%', true),
                const Divider(height: 24),
                _buildSettingToggleTile('SMS Breakdown Alerts to Control Center', 'Dispatch emergency support automatically', true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingToggleTile(String title, String subtitle, bool initialVal) {
    return StatefulBuilder(
      builder: (context, setTileState) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
              ],
            )),
            const SizedBox(width: 12),
            Switch(
              value: initialVal,
              activeThumbColor: AppColors.primary,
              onChanged: (val) {
                setTileState(() => initialVal = val);
              },
            ),
          ],
        );
      },
    );
  }
}

/// Page title on the left and actions on the right, wrapping when narrow.
class _ResponsiveHeader extends StatelessWidget {
  const _ResponsiveHeader({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 16,
        children: children,
      ),
    );
  }
}

/// Equal-width cards side by side, stacked when there is little room.
class _ResponsiveCards extends StatelessWidget {
  const _ResponsiveCards({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 600 ? 1 : children.length;
        final width =
            (constraints.maxWidth - 20 * (columns - 1)) / columns;
        return Wrap(
          spacing: 20,
          runSpacing: 16,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Lets a wide table scroll sideways instead of squashing its columns.
class _ScrollableTable extends StatelessWidget {
  const _ScrollableTable({required this.child});

  static const double _minWidth = 860;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: constraints.maxWidth < _minWidth
              ? _minWidth
              : constraints.maxWidth,
          child: child,
        ),
      ),
    );
  }
}

class _BusModel {
  String id;
  String route;
  String driver;
  int occupancyPercent;
  String status;

  _BusModel({
    required this.id,
    required this.route,
    required this.driver,
    required this.occupancyPercent,
    required this.status,
  });
}

class _ReportItemModel {
  String type;
  String? busId;
  String location;
  String timeAgo;
  String status;
  String flagColorType;

  _ReportItemModel({
    required this.type,
    this.busId,
    required this.location,
    required this.timeAgo,
    required this.status,
    required this.flagColorType,
  });
}

// Painters
class _DemandForecastPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= 4; i++) {
      final y = size.height * (i / 4);
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final actualPoints = [
      Offset(0, size.height * (1.0 - 0.42)),
      Offset(size.width * (1 / 7), size.height * (1.0 - 0.38)),
      Offset(size.width * (2 / 7), size.height * (1.0 - 0.56)),
      Offset(size.width * (3 / 7), size.height * (1.0 - 0.62)),
    ];

    final predictedPoints = [
      Offset(0, size.height * (1.0 - 0.42)),
      Offset(size.width * (1 / 7), size.height * (1.0 - 0.38)),
      Offset(size.width * (2 / 7), size.height * (1.0 - 0.56)),
      Offset(size.width * (3 / 7), size.height * (1.0 - 0.62)),
      Offset(size.width * (4 / 7), size.height * (1.0 - 0.68)),
      Offset(size.width * (5 / 7), size.height * (1.0 - 0.74)),
      Offset(size.width * (6 / 7), size.height * (1.0 - 0.82)),
      Offset(size.width, size.height * (1.0 - 0.88)),
    ];

    final predPath = Path();
    predPath.moveTo(predictedPoints[0].dx, predictedPoints[0].dy);
    for (int i = 0; i < predictedPoints.length - 1; i++) {
      final p0 = predictedPoints[i];
      final p1 = predictedPoints[i + 1];
      final control1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final control2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      predPath.cubicTo(control1.dx, control1.dy, control2.dx, control2.dy, p1.dx, p1.dy);
    }

    final predPaint = Paint()
      ..color = AppColors.warning
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    _drawDashedPath(canvas, predPath, predPaint);

    final actPath = Path();
    actPath.moveTo(actualPoints[0].dx, actualPoints[0].dy);
    for (int i = 0; i < actualPoints.length - 1; i++) {
      final p0 = actualPoints[i];
      final p1 = actualPoints[i + 1];
      final control1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final control2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      actPath.cubicTo(control1.dx, control1.dy, control2.dx, control2.dy, p1.dx, p1.dy);
    }

    final actPaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    canvas.drawPath(actPath, actPaint);

    final dotPaint = Paint()..color = AppColors.primary;
    final innerDotPaint = Paint()..color = Colors.white;
    for (final pt in actualPoints) {
      canvas.drawCircle(pt, 5, dotPaint);
      canvas.drawCircle(pt, 2.5, innerDotPaint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double startX = p1.dx;
    while (startX < p2.dx) {
      canvas.drawLine(
        Offset(startX, p1.dy),
        Offset((startX + dashWidth).clamp(p1.dx, p2.dx), p1.dy),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        const length = 6.0;
        final extractPath = metric.extractPath(distance, distance + length);
        canvas.drawPath(extractPath, paint);
        distance += length + 4.0;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HourlyPassengerChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= 4; i++) {
      final y = size.height * (i / 4);
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final values = [
      0.10, 0.45, 0.92, 0.75, 0.42, 0.38, 0.50, 0.55, 0.42, 0.45, 0.68, 0.95, 0.76, 0.46, 0.35
    ];

    final barCount = values.length;
    final totalSpacing = size.width * 0.35;
    final barWidth = (size.width - totalSpacing) / barCount;
    final gap = totalSpacing / (barCount - 1);

    final barPaint = Paint()
      ..color = AppColors.aqua
      ..style = PaintingStyle.fill;

    for (int i = 0; i < barCount; i++) {
      final x = i * (barWidth + gap);
      final barHeight = size.height * values[i];
      final y = size.height - barHeight;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, barWidth, barHeight),
        const Radius.circular(4),
      );

      canvas.drawRRect(rect, barPaint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double startX = p1.dx;
    while (startX < p2.dx) {
      canvas.drawLine(
        Offset(startX, p1.dy),
        Offset((startX + dashWidth).clamp(p1.dx, p2.dx), p1.dy),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RevenueTrendChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= 4; i++) {
      final y = size.height * (i / 4);
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = [
      Offset(0, size.height * (1.0 - 180 / 260)),
      Offset(size.width * 0.2, size.height * (1.0 - 195 / 260)),
      Offset(size.width * 0.4, size.height * (1.0 - 220 / 260)),
      Offset(size.width * 0.6, size.height * (1.0 - 215 / 260)),
      Offset(size.width * 0.8, size.height * (1.0 - 250 / 260)),
      Offset(size.width, size.height * (1.0 - 245 / 260)),
    ];

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      path.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx, controlPoint2.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.success.withValues(alpha: 0.18),
          AppColors.success.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = AppColors.success
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const dashWidth = 4.0;
    const dashSpace = 4.0;
    double startX = p1.dx;
    while (startX < p2.dx) {
      canvas.drawLine(
        Offset(startX, p1.dy),
        Offset((startX + dashWidth).clamp(p1.dx, p2.dx), p1.dy),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DailyPassengersChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final points = [
      Offset(0, size.height * 0.4),
      Offset(size.width * 0.16, size.height * 0.5),
      Offset(size.width * 0.33, size.height * 0.2),
      Offset(size.width * 0.5, size.height * 0.3),
      Offset(size.width * 0.66, size.height * 0.1),
      Offset(size.width * 0.83, size.height * 0.6),
      Offset(size.width, size.height * 0.7),
    ];

    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlPoint1 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p0.dy);
      final controlPoint2 = Offset(p0.dx + (p1.dx - p0.dx) / 2, p1.dy);
      path.cubicTo(controlPoint1.dx, controlPoint1.dy, controlPoint2.dx,
          controlPoint2.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withValues(alpha: 0.15),
          AppColors.primary.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FleetStatusDonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 22.0;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    paint.color = AppColors.success;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -1.57,
      4.52,
      false,
      paint,
    );

    paint.color = AppColors.warning;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      2.95,
      0.75,
      false,
      paint,
    );

    paint.color = AppColors.danger;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      3.70,
      0.31,
      false,
      paint,
    );

    paint.color = AppColors.textMuted;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      4.01,
      0.69,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.divider.withValues(alpha: 0.6)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, size.height * 0.25), Offset(size.width, size.height * 0.25), paint);
    canvas.drawLine(Offset(0, size.height * 0.55), Offset(size.width, size.height * 0.55), paint);
    canvas.drawLine(Offset(0, size.height * 0.85), Offset(size.width, size.height * 0.85), paint);

    canvas.drawLine(Offset(size.width * 0.25, 0), Offset(size.width * 0.25, size.height), paint);
    canvas.drawLine(Offset(size.width * 0.55, 0), Offset(size.width * 0.55, size.height), paint);
    canvas.drawLine(Offset(size.width * 0.85, 0), Offset(size.width * 0.85, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
