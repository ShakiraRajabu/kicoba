// lib/layouts/admin_layout.dart
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../pages/admin/Dividends/dividends_page.dart';
import '../pages/admin/Contributions/contribution_types_page.dart';
import '../pages/admin/Contributions/contributions_page.dart';
import '../pages/admin/Loans/loan_applications/loan_applications_page.dart';
import '../pages/admin/Loans/loan_products/loan_products_page.dart';
import '../pages/admin/Permissions/permissions_page.dart';
import '../pages/admin/Roles/roles_page.dart';
import '../pages/admin/attendence/attendance_page.dart';
import '../pages/admin/cycles_page.dart';
import '../pages/admin/members/member_list_page.dart';
import '../pages/admin/members/view_member_page.dart';
import '../pages/admin/repayments/loan_repayments_page.dart';
import '../pages/admin/users/users_page.dart';
import '../widgets/admin/admin_header.dart';
import '../widgets/admin/admin_sidebar.dart';
import '../widgets/admin/admin_bottom_nav.dart';
import '../widgets/common/app_footer.dart';

class AdminLayout extends StatefulWidget {
  final String pageTitle;
  final UserModel user;
  final Widget child;
  final VoidCallback onLogout;

  const AdminLayout({
    super.key,
    required this.pageTitle,
    required this.user,
    required this.child,
    required this.onLogout,
  });

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  int _currentIndex = 0;

  /// When non-null, the layout shows the member details (view) page for
  /// this member id instead of the section selected in the sidebar.
  int? _viewingMemberId;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Below this width we switch to the mobile layout: no permanent sidebar,
  // navigation moves into a drawer + bottom navigation bar instead.
  static const double _mobileBreakpoint = 900;

  /// Sidebar index of the "User Management > Users" item.
  static const int _usersIndex = 1;

  /// Sidebar index of the "User Management > Roles" item.
  static const int _rolesIndex = 2;

  /// Sidebar index of the "User Management > Permissions" item.
  static const int _permissionsIndex = 3;

  /// Sidebar index of the "Members > List Members" item.
  static const int _membersIndex = 4;

  /// Sidebar index of the "Members > Attendance" item.
  static const int _attendanceIndex = 5;

  /// Sidebar index of the "Members > Dividends" item.
  static const int _dividendsIndex = 6;

  /// Sidebar index of the "Members > Cycles" item.
  static const int _cyclesIndex = 7;

  /// Sidebar index of the "Loan Management > Loan Products" item.
  static const int _loanProductsIndex = 8;

  /// Sidebar index of the "Loan Management > All Loans" item.
  static const int _allLoansIndex = 9;

  /// Sidebar index of the "Loan Management > Loan Applications" item.
  static const int _loanApplicationsIndex = 10;

  /// Sidebar index of the "Loan Management > Loan Repayments" item.
  static const int _loanRepaymentsIndex = 11;

  /// Sidebar index of the "Contributions > List Contributions" item.
  static const int _contributionsIndex = 12;

  /// Sidebar index of the "Contributions > Contribution Types" item.
  static const int _contributionTypesIndex = 13;

  /// Resolves which page should currently be rendered inside the layout.
  Widget _buildCurrentPage() {
    // Member details (view) page takes precedence while open.
    final int? viewingId = _viewingMemberId;
    if (viewingId != null) {
      return MemberDetailsPage(
        memberId: viewingId,
        onBack: () {
          setState(() {
            _viewingMemberId = null;
          });
        },
      );
    }

    if (_currentIndex == _usersIndex) {
      return const UsersPage();
    }

    if (_currentIndex == _rolesIndex) {
      return const RolesPage();
    }

    if (_currentIndex == _permissionsIndex) {
      return const PermissionsPage();
    }

    if (_currentIndex == _membersIndex) {
      return MembersPage(
        onViewMember: (member) {
          setState(() {
            _viewingMemberId = member['id'] as int;
          });
        },
      );
    }

    if (_currentIndex == _attendanceIndex) {
      return const AttendancePage();
    }

    if (_currentIndex == _dividendsIndex) {
      return const DividendsPage();
    }

    if (_currentIndex == _cyclesIndex) {
      return const CyclesPage();
    }

    if (_currentIndex == _allLoansIndex ||
        _currentIndex == _loanApplicationsIndex) {
      return const LoanApplicationsPage();
    }

    if (_currentIndex == _loanProductsIndex) {
      return const LoanProductsPage();
    }

    if (_currentIndex == _loanRepaymentsIndex) {
      return const LoanRepaymentsPage();
    }

    if (_currentIndex == _contributionsIndex) {
      return const ContributionsPage();
    }

    if (_currentIndex == _contributionTypesIndex) {
      return const ContributionTypesPage();
    }

    // Dashboard and any not-yet-implemented sections fall back to the
    // initial child provided by the parent.
    return widget.child;
  }

  String get _currentTitle {
    if (_viewingMemberId != null) return 'Member Details';
    if (_currentIndex == _usersIndex) return 'Users';
    if (_currentIndex == _rolesIndex) return 'Roles';
    if (_currentIndex == _permissionsIndex) return 'Permissions';
    if (_currentIndex == _membersIndex) return 'Members';
    if (_currentIndex == _attendanceIndex) return 'Attendance';
    if (_currentIndex == _dividendsIndex) return 'Dividends';
    if (_currentIndex == _cyclesIndex) return 'Cycles';
    if (_currentIndex == _loanProductsIndex) return 'Loan Products';
    if (_currentIndex == _allLoansIndex) return 'All Loans';
    if (_currentIndex == _loanApplicationsIndex) return 'Loan Applications';
    if (_currentIndex == _loanRepaymentsIndex) return 'Loan Repayments';
    if (_currentIndex == _contributionsIndex) return 'Contributions';
    if (_currentIndex == _contributionTypesIndex) return 'Contribution Types';
    return widget.pageTitle;
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < _mobileBreakpoint;

    final Widget mainContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Existing Admin Header.
        // SafeArea pushes the header BELOW the phone's status bar
        // (clock/battery/signal) so the two never overlap.
        SafeArea(
          bottom: false,
          child: AdminHeader(
            pageTitle: _currentTitle,
            user: widget.user,
            onMenuPressed: () {
              if (isMobile) {
                _scaffoldKey.currentState?.openDrawer();
              }
            },
            onLogout: widget.onLogout,
          ),
        ),

        // Dashboard Content (each page handles its own scrolling)
        Expanded(
          child: _buildCurrentPage(),
        ),

        // Existing Admin Footer (hidden on mobile to save space)
        if (!isMobile) const AdminFooter(),
      ],
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      // On mobile the sidebar becomes a slide-in drawer.
      drawer: isMobile ? _buildDrawer() : null,
      body: isMobile
          ? mainContent
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Existing Admin Sidebar (desktop only)
                AdminSidebar(
                  currentIndex: _currentIndex,
                  onItemSelected: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                ),
                Expanded(child: mainContent),
              ],
            ),
      // Mobile bottom navigation (desktop keeps the sidebar instead).
      bottomNavigationBar: isMobile
          ? AdminBottomNav(
              currentIndex: _currentIndex,
              onItemSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            )
          : null,
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: AdminSidebar(
          currentIndex: _currentIndex,
          onItemSelected: (index) {
            Navigator.pop(context); // Close the drawer after selection.
            setState(() {
              _currentIndex = index;
            });
          },
        ),
      ),
    );
  }
}