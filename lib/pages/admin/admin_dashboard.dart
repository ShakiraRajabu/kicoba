// lib/pages/admin/admin_dashboard.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  // Breakpoint below which the dashboard switches to the mobile layout.
  static const double _narrowBreakpoint = 720;

  // Mock monthly trend data (in millions of TSh) for the last 6 months,
  // rendered by the Financial Overview line chart.
  final List<double> _monthlyContributions = [22.4, 26.1, 24.8, 30.2, 28.5, 34.5];
  final List<double> _monthlyRepayments = [18.2, 21.5, 19.8, 25.4, 23.1, 32.0];

  /// Short month labels (e.g. "Mar", "Apr") for the last 6 months.
  List<String> get _monthLabels {
    final DateTime now = DateTime.now();
    return List<String>.generate(
      6,
      (int i) =>
          DateFormat('MMM').format(DateTime(now.year, now.month - (5 - i))),
    );
  }

  // Date range for filtering
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );

  // Metrics data (mock)
  final Map<String, dynamic> metrics = {
    'loans': {
      'active_count': 48,
      'total_disbursed': 245000000,
      'outstanding_balance': 85000000,
      'total_interest': 12500000,
      'total_principal': 125000000,
    },
    'repayments': {
      'total_amount': 32000000,
      'principal_paid': 21800000,
    },
    'contributions': {
      'total_amount': 34500000,
      'count': 156,
      'by_type': {
        'savings': {'total': 28500000, 'count': 98},
        'shares': {'total': 6000000, 'count': 58},
      }
    },
    'members': {
      'active': 890,
      'total': 1284,
    },
    'expenses': {
      'total': 8500000,
    },
    'accounts': {
      'total_savings': 210000000,
      'total_shares': 125000000,
    }
  };

  // Mock loan applications
  final List<Map<String, dynamic>> loanApplications = [
    {
      'member': 'John Doe',
      'email': 'john@example.com',
      'amount': 5000000,
      'date': DateTime.now().subtract(const Duration(hours: 2)),
      'status': 'Pending',
    },
    {
      'member': 'Jane Smith',
      'email': 'jane@example.com',
      'amount': 3000000,
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'status': 'Disbursed',
    },
    {
      'member': 'Michael Brown',
      'email': 'michael@example.com',
      'amount': 7500000,
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'status': 'Active',
    },
    {
      'member': 'Sarah Wilson',
      'email': 'sarah@example.com',
      'amount': 2500000,
      'date': DateTime.now().subtract(const Duration(days: 3)),
      'status': 'Pending',
    },
    {
      'member': 'David Kim',
      'email': 'david@example.com',
      'amount': 10000000,
      'date': DateTime.now().subtract(const Duration(days: 4)),
      'status': 'Overdue',
    },
  ];

  // Mock upcoming repayments
  final List<Map<String, dynamic>> upcomingRepayments = [
    {
      'member': 'Emily Davis',
      'amount': 150000,
      'due_date': DateTime.now().add(const Duration(days: 2)),
      'status': 'Pending',
    },
    {
      'member': 'Robert Taylor',
      'amount': 250000,
      'due_date': DateTime.now().add(const Duration(days: 5)),
      'status': 'Pending',
    },
    {
      'member': 'Lisa Anderson',
      'amount': 180000,
      'due_date': DateTime.now().add(const Duration(days: 8)),
      'status': 'Pending',
    },
    {
      'member': 'James Martin',
      'amount': 320000,
      'due_date': DateTime.now().add(const Duration(days: 12)),
      'status': 'Pending',
    },
  ];

  // Mock account balances
  final List<Map<String, dynamic>> accountBalances = [
    {'type': 'savings', 'name': 'Savings Accounts', 'icon': Icons.savings, 'balance': 210000000, 'accounts': 890},
    {'type': 'shares', 'name': 'Share Capital', 'icon': Icons.business_center, 'balance': 125000000, 'accounts': 456},
    {'type': 'withdrawable', 'name': 'Withdrawable Deposits', 'icon': Icons.attach_money, 'balance': 45000000, 'accounts': 234},
    {'type': 'non_withdrawable', 'name': 'Non-Withdrawable', 'icon': Icons.lock, 'balance': 28000000, 'accounts': 123},
    {'type': 'guarantee', 'name': 'Guarantee Funds', 'icon': Icons.shield, 'balance': 15000000, 'accounts': 67},
  ];

  // Mock recent transactions
  final List<Map<String, dynamic>> recentTransactions = [
    {'member': 'John Doe', 'type': 'credit', 'amount': 500000, 'description': 'Savings deposit'},
    {'member': 'Jane Smith', 'type': 'debit', 'amount': 250000, 'description': 'Loan repayment'},
    {'member': 'Michael Brown', 'type': 'credit', 'amount': 1000000, 'description': 'Share purchase'},
    {'member': 'Sarah Wilson', 'type': 'debit', 'amount': 150000, 'description': 'Withdrawal'},
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < _narrowBreakpoint;
        final double gap = isNarrow ? 14 : 24;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isNarrow ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Header with Date Filter
              _buildPageHeader(isNarrow),
              SizedBox(height: gap),

              // Metrics Cards
              _buildMetricsCards(isNarrow),
              SizedBox(height: gap),

              // Financial Overview + Loan Portfolio
              if (isNarrow) ...[
                _buildFinancialOverview(isNarrow),
                SizedBox(height: gap),
                _buildLoanPortfolio(),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 8, child: _buildFinancialOverview(false)),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: _buildLoanPortfolio()),
                  ],
                ),
              SizedBox(height: gap),

              // Mini Cards
              _buildMiniCards(isNarrow),
              SizedBox(height: gap),

              // Recent Loan Applications + Upcoming Repayments
              if (isNarrow) ...[
                _buildRecentLoanApplications(),
                SizedBox(height: gap),
                _buildUpcomingRepayments(),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _buildRecentLoanApplications()),
                    const SizedBox(width: 16),
                    Expanded(flex: 4, child: _buildUpcomingRepayments()),
                  ],
                ),
              SizedBox(height: gap),

              // Account Balances + Recent Transactions
              if (isNarrow) ...[
                _buildAccountBalances(true),
                SizedBox(height: gap),
                _buildRecentTransactions(),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: _buildAccountBalances(false)),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: _buildRecentTransactions()),
                  ],
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  /// Lays out [children] in a grid of [columns] per row using Expanded
  /// widgets so every card shares the available width equally.
  Widget _buildCardGrid({
    required List<Widget> children,
    required int columns,
    double spacing = 12,
  }) {
    final List<Widget> rows = [];
    for (int i = 0; i < children.length; i += columns) {
      final List<Widget> rowChildren = [];
      for (int j = i; j < i + columns && j < children.length; j++) {
        if (j > i) rowChildren.add(SizedBox(width: spacing));
        rowChildren.add(Expanded(child: children[j]));
      }
      // NOTE: no CrossAxisAlignment.stretch here — this grid lives inside a
      // SingleChildScrollView where the vertical (cross-axis) constraint is
      // unbounded, and stretching against an unbounded axis throws.
      rows.add(Row(children: rowChildren));
      if (i + columns < children.length) {
        rows.add(SizedBox(height: spacing));
      }
    }
    return Column(children: rows);
  }

  // Page Header with Date Range Picker
  Widget _buildPageHeader(bool isNarrow) {
    final Widget titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Home',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF2563EB),
                ),
              ),
            ),
            const Text(
              ' / Dashboard',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ],
    );

    final Widget datePicker = InkWell(
      onTap: () => _selectDateRange(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xFFE2E8F0),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_today,
              size: 16,
              color: Color(0xFF64748B),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${DateFormat('MMM d, yyyy').format(_selectedDateRange.start)} - ${DateFormat('MMM d, yyyy').format(_selectedDateRange.end)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.arrow_drop_down,
              size: 20,
              color: Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: isNarrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleBlock,
                const SizedBox(height: 12),
                datePicker,
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [titleBlock, datePicker],
            ),
    );
  }

  // Metrics Cards
  Widget _buildMetricsCards(bool isNarrow) {
    return _buildCardGrid(
      columns: isNarrow ? 2 : 4,
      children: [
        _buildMetricCard(
          compact: isNarrow,
          icon: Icons.business_center,
          title: 'Active Loans',
          value: '${metrics['loans']['active_count']}',
          subtitle: 'Total Disbursed',
          subtitleValue: 'TSh ${_formatCurrency(metrics['loans']['total_disbursed'])}',
          progress: 75,
          color: Colors.blue,
        ),
        _buildMetricCard(
          compact: isNarrow,
          icon: Icons.check_circle,
          title: 'Monthly Repayments',
          value: 'TSh ${_formatCurrency(metrics['repayments']['total_amount'])}',
          subtitle: 'Principal Collected',
          subtitleValue: 'TSh ${_formatCurrency(metrics['repayments']['principal_paid'])}',
          progress: 68,
          color: Colors.green,
        ),
        _buildMetricCard(
          compact: isNarrow,
          icon: Icons.pie_chart,
          title: 'Monthly Contributions',
          value: 'TSh ${_formatCurrency(metrics['contributions']['total_amount'])}',
          subtitle: 'Savings Contributions',
          subtitleValue: 'TSh ${_formatCurrency(_getSavingsAmount())}',
          progress: 82,
          color: Colors.orange,
        ),
        _buildMetricCard(
          compact: isNarrow,
          icon: Icons.people,
          title: 'Active Members',
          value: '${metrics['members']['active']}',
          subtitle: 'Total Members',
          subtitleValue: '${metrics['members']['total']} registered',
          progress: 69,
          color: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required String subtitleValue,
    required int progress,
    required Color color,
    bool compact = false,
  }) {
    final Widget iconBadge = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );

    final Widget subtitleRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF94A3B8),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            subtitleValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );

    final Widget progressBar = ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: progress / 100,
        backgroundColor: const Color(0xFFF1F5F9),
        valueColor: AlwaysStoppedAnimation<Color>(color),
        minHeight: 4,
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                iconBadge,
                const SizedBox(height: 10),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 10),
                subtitleRow,
                const SizedBox(height: 6),
                progressBar,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    iconBadge,
                    const SizedBox(width: 12),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                subtitleRow,
                const SizedBox(height: 6),
                progressBar,
              ],
            ),
    );
  }

  // Financial Overview
  Widget _buildFinancialOverview(bool isNarrow) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: const Text(
                    'Financial Overview',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'View Report',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Monthly trends line chart (real graph).
          _buildFinancialChart(),

          // Footer with summary stats
          Padding(
            padding: const EdgeInsets.all(12),
            child: _buildCardGrid(
              columns: isNarrow ? 2 : 4,
              spacing: 10,
              children: [
                _buildFinancialSummaryItem(
                  'Total Loans Outstanding',
                  'TSh ${_formatCurrency(metrics['loans']['outstanding_balance'])}',
                  Colors.blue,
                ),
                _buildFinancialSummaryItem(
                  'Monthly Repayments',
                  'TSh ${_formatCurrency(metrics['repayments']['total_amount'])}',
                  Colors.green,
                ),
                _buildFinancialSummaryItem(
                  'Monthly Contributions',
                  'TSh ${_formatCurrency(metrics['contributions']['total_amount'])}',
                  Colors.orange,
                ),
                _buildFinancialSummaryItem(
                  'Monthly Expenses',
                  'TSh ${_formatCurrency(metrics['expenses']['total'])}',
                  Colors.grey,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialSummaryItem(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: 0.5,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 3,
            ),
          ),
        ],
      ),
    );
  }

  // Loan Portfolio
  Widget _buildLoanPortfolio() {
    final activeLoans = metrics['loans']['active_count'];
    final totalLoans = 120; // mock total
    final percentage = (activeLoans / totalLoans * 100).round();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          '48',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Active Loans',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$percentage%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // White area sparkline inside the blue header — the Flutter
                // equivalent of the web "total-sales-color-graph".
                SizedBox(
                  height: 64,
                  width: double.infinity,
                  child: _buildHeaderSparkline(),
                ),
              ],
            ),
          ),
          // Loan status rows — same content/style as the web card body.
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildLoanStatusRow(
                  icon: Icons.check_circle,
                  color: Colors.green,
                  title: 'Disbursed Loans',
                  count: '45 loans',
                  amount: 'TSh ${_formatCurrency(85000000)}',
                  amountLabel: 'Total Amount',
                ),
                const Divider(height: 24, color: Color(0xFFE2E8F0)),
                _buildLoanStatusRow(
                  icon: Icons.access_time,
                  color: Colors.orange,
                  title: 'Pending Approval',
                  count: '12 loans',
                  amount: 'TSh ${_formatCurrency(32000000)}',
                  amountLabel: 'Requested Amount',
                ),
                const Divider(height: 24, color: Color(0xFFE2E8F0)),
                _buildLoanStatusRow(
                  icon: Icons.error_outline,
                  color: Colors.red,
                  title: 'Overdue Loans',
                  count: '8 loans',
                  amount: 'TSh ${_formatCurrency(18000000)}',
                  amountLabel: 'Outstanding',
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
            ),
            child: Center(
              child: TextButton(
                onPressed: () {},
                child: const Text(
                  'View All Loans',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Real line chart showing contributions / repayments / expenses trends
  /// over the last 6 months.
  Widget _buildFinancialChart() {
    final List<String> months = _monthLabels;

    List<FlSpot> toSpots(List<double> values) => List<FlSpot>.generate(
          values.length,
          (int i) => FlSpot(i.toDouble(), values[i]),
        );

    LineChartBarData buildLine(Color color, List<double> values) {
      return LineChartBarData(
        spots: toSpots(values),
        isCurved: true,
        curveSmoothness: 0.35,
        color: color,
        barWidth: 2.5,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: false),
        // Gradient fill under the curve — the same look as the ApexCharts
        // area chart used by the KICOBA web "payment-records-chart".
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.30), color.withValues(alpha: 0.02)],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 210,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 40,
                minX: 0,
                maxX: (months.length - 1).toDouble(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 10,
                  getDrawingHorizontalLine: (double value) => const FlLine(
                    color: Color(0xFFE2E8F0),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 10,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        if (value == 0) return const SizedBox.shrink();
                        return Text(
                          '${value.toInt()}M',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF94A3B8),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: 1,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final int index = value.toInt();
                        if (index < 0 || index >= months.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            months[index],
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  buildLine(const Color(0xFF2563EB), _monthlyContributions),
                  buildLine(const Color(0xFF10B981), _monthlyRepayments),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              _buildChartLegendItem(const Color(0xFF2563EB), 'Contributions'),
              _buildChartLegendItem(const Color(0xFF10B981), 'Repayments'),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildChartLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  /// Small white area sparkline rendered inside the blue gradient header —
  /// the Flutter equivalent of the web "total-sales-color-graph".
  Widget _buildHeaderSparkline() {
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 6,
        minY: 0,
        maxY: 10,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: const [
              FlSpot(0, 3),
              FlSpot(1, 5),
              FlSpot(2, 4),
              FlSpot(3, 7),
              FlSpot(4, 5),
              FlSpot(5, 8),
              FlSpot(6, 9),
            ],
            isCurved: true,
            curveSmoothness: 0.35,
            color: Colors.white,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.35),
                  Colors.white.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Loan status row — mirrors the web Loan Portfolio card body
  /// (round icon avatar + title/count on the left, amount on the right).
  Widget _buildLoanStatusRow({
    required IconData icon,
    required Color color,
    required String title,
    required String count,
    required String amount,
    required String amountLabel,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0F172A),
                ),
              ),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              amount,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              amountLabel,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Tiny area sparkline used by the three mini cards — the Flutter
  /// equivalent of the web "task-completed / new-tasks / project-done"
  /// area charts.
  Widget _buildMiniSparkline(Color color, List<double> values) {
    final double maxValue =
        values.reduce((double a, double b) => a > b ? a : b);
    return SizedBox(
      height: 46,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (values.length - 1).toDouble(),
          minY: 0,
          maxY: maxValue * 1.25,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: List<FlSpot>.generate(
                values.length,
                (int i) => FlSpot(i.toDouble(), values[i]),
              ),
              isCurved: true,
              curveSmoothness: 0.35,
              color: color,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.02)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Mini Cards
  Widget _buildMiniCards(bool isNarrow) {
    return _buildCardGrid(
      columns: isNarrow ? 1 : 3,
      children: [
        _buildMiniCard(
          icon: Icons.savings,
          title: 'Savings Balance',
          subtitle: 'Total member savings',
          value: 'TSh ${_formatCurrency(metrics['accounts']['total_savings'])}',
          color: Colors.blue,
          detail: '${_getAccountCount('savings')} accounts',
          detailLabel: 'active savings',
          sparkValues: const [4, 6, 5, 8, 7, 10],
        ),
        _buildMiniCard(
          icon: Icons.trending_up,
          title: 'Interest Earned',
          subtitle: 'Total loan interest',
          value: 'TSh ${_formatCurrency(metrics['loans']['total_interest'])}',
          color: Colors.green,
          detail: '${_calculateInterestRate()}%',
          detailLabel: 'avg interest rate',
          sparkValues: const [3, 5, 4, 6, 8, 7],
        ),
        _buildMiniCard(
          icon: Icons.percent,
          title: 'Collection Rate',
          subtitle: 'Repayment efficiency',
          value: '${_calculateCollectionRate()}%',
          color: Colors.orange,
          detail: '${metrics['contributions']['count']}',
          detailLabel: 'transactions this period',
          sparkValues: const [5, 4, 6, 5, 7, 8],
        ),
      ],
    );
  }

  Widget _buildMiniCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required Color color,
    required String detail,
    required String detailLabel,
    required List<double> sparkValues,
  }) {
    final Widget leading = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );

    final Widget titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF64748B),
          ),
        ),
      ],
    );

    final Widget valueText = Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: Color(0xFF0F172A),
      ),
    );

    final Widget detailValue = Text(
      detail,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );

    final Widget detailLabelText = Text(
      detailLabel,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 10,
        color: Color(0xFF94A3B8),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header: icon + titles on the left, big value on the right —
          // same arrangement as the web mini cards.
          Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(child: titleBlock),
              const SizedBox(width: 12),
              valueText,
            ],
          ),
          const SizedBox(height: 12),
          // Body: area sparkline on the left, stats on the right — mirrors
          // the web "task-completed / new-tasks / project-done" charts.
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 3,
                child: _buildMiniSparkline(color, sparkValues),
              ),
              const SizedBox(width: 12),
              Flexible(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    detailValue,
                    const SizedBox(height: 2),
                    detailLabelText,
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Recent Loan Applications
  Widget _buildRecentLoanApplications() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: const Text(
                    'Recent Loan Applications',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          // Horizontally scrollable table so it works on any screen size.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 600,
              child: Column(
                children: [
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    color: const Color(0xFFF8FAFC),
                    child: const Row(
                      children: [
                        Expanded(flex: 3, child: Text('Member', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        Expanded(flex: 2, child: Text('Loan Amount', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        Expanded(flex: 2, child: Text('Application Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        Expanded(flex: 2, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                        Expanded(flex: 1, child: Text('', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                      ],
                    ),
                  ),
                  // Table Body
                  ...loanApplications.map((loan) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: const Color(0xFFE2E8F0).withValues(alpha: 0.5),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                loan['member'],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                loan['email'],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'TSh ${_formatCurrency(loan['amount'])}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            DateFormat('dd/MM/yyyy HH:mm').format(loan['date']),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _buildStatusBadge(loan['status']),
                        ),
                        Expanded(
                          flex: 1,
                          child: IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.visibility, size: 18, color: Color(0xFF94A3B8)),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
            ),
            child: Center(
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('View All Loans'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Upcoming Repayments
  Widget _buildUpcomingRepayments() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: const Text(
                    'Upcoming Repayments',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: upcomingRepayments.map((repayment) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('dd').format(repayment['due_date']),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            Text(
                              DateFormat('MMM').format(repayment['due_date']),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              repayment['member'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'TSh ${_formatCurrency(repayment['amount'])} due',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          repayment['status'],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
            ),
            child: Center(
              child: TextButton(
                onPressed: () {},
                child: const Text(
                  'View All Repayments',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Account Balances
  Widget _buildAccountBalances(bool isNarrow) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: const Text(
                    'Account Balances',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: accountBalances.asMap().entries.map((entry) {
                final index = entry.key;
                final account = entry.value;
                final progress = [75, 60, 45, 35, 25][index];

                final Widget iconBox = Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    account['icon'] as IconData,
                    color: const Color(0xFF2563EB),
                    size: 18,
                  ),
                );

                final Widget nameBlock = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account['name'],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '${account['accounts']} accounts',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                );

                final Widget amountText = Text(
                  'TSh ${_formatCurrency(account['balance'])}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                );

                final Widget progressBar = ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress / 100,
                    backgroundColor: const Color(0xFFF1F5F9),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF2563EB),
                    ),
                    minHeight: 6,
                  ),
                );

                return Column(
                  children: [
                    if (isNarrow)
                      // Mobile: name + amount on one line, progress bar below.
                      Column(
                        children: [
                          Row(
                            children: [
                              iconBox,
                              const SizedBox(width: 12),
                              Expanded(child: nameBlock),
                              const SizedBox(width: 8),
                              amountText,
                            ],
                          ),
                          const SizedBox(height: 8),
                          progressBar,
                        ],
                      )
                    else
                      // Desktop: everything on one line.
                      Row(
                        children: [
                          iconBox,
                          const SizedBox(width: 12),
                          Expanded(flex: 2, child: nameBlock),
                          Expanded(
                            flex: 1,
                            child: progressBar,
                          ),
                          const SizedBox(width: 12),
                          amountText,
                        ],
                      ),
                    if (index < accountBalances.length - 1)
                      const Divider(height: 16, color: Color(0xFFE2E8F0)),
                  ],
                );
              }).toList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
            ),
            child: Center(
              child: TextButton(
                onPressed: () {},
                child: const Text(
                  'View All Accounts',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Recent Transactions
  Widget _buildRecentTransactions() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: const Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: recentTransactions.map((transaction) {
                final isCredit = transaction['type'] == 'credit';
                final color = isCredit ? Colors.green : Colors.red;
                final icon = isCredit ? Icons.arrow_downward : Icons.arrow_upward;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1,
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(icon, color: color, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transaction['member'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              '${transaction['description']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${isCredit ? '+' : '-'}TSh ${_formatCurrency(transaction['amount'])}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
            ),
            child: Center(
              child: TextButton(
                onPressed: () {},
                child: const Text(
                  'View All Transactions',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widgets
  Widget _buildStatusBadge(String status) {
    Color color;
    Color bgColor;

    switch (status.toLowerCase()) {
      case 'disbursed':
        color = Colors.green.shade700;
        bgColor = Colors.green.withValues(alpha: 0.1);
        break;
      case 'pending':
        color = Colors.orange.shade700;
        bgColor = Colors.orange.withValues(alpha: 0.1);
        break;
      case 'active':
        color = Colors.blue.shade700;
        bgColor = Colors.blue.withValues(alpha: 0.1);
        break;
      case 'overdue':
        color = Colors.red.shade700;
        bgColor = Colors.red.withValues(alpha: 0.1);
        break;
      default:
        color = Colors.grey.shade700;
        bgColor = Colors.grey.withValues(alpha: 0.1);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // Helper Methods
  String _formatCurrency(int amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toString();
  }

  int _getAccountCount(String type) {
    // Mock counts
    final counts = {
      'savings': 890,
      'shares': 456,
      'withdrawable': 234,
      'non_withdrawable': 123,
      'guarantee': 67,
    };
    return counts[type] ?? 0;
  }

  int _getSavingsAmount() {
    return 28500000; // Mock savings amount
  }

  int _calculateInterestRate() {
    final totalInterest = metrics['loans']['total_interest'];
    final totalPrincipal = metrics['loans']['total_principal'];
    if (totalPrincipal == 0) return 0;
    return ((totalInterest / totalPrincipal) * 100).round();
  }

  int _calculateCollectionRate() {
    final totalRepayments = metrics['repayments']['total_amount'];
    final totalPrincipal = metrics['loans']['total_principal'];
    if (totalPrincipal == 0) return 0;
    return ((totalRepayments / totalPrincipal) * 100).round();
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2563EB),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDateRange) {
      setState(() {
        _selectedDateRange = picked;
      });
      // TODO: Reload data with new date range
    }
  }
}