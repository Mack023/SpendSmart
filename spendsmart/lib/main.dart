import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const SpendSmartApp());
}

class SpendSmartApp extends StatelessWidget {
  const SpendSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SpendSmart',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF17945F),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7FAF8),
        useMaterial3: true,
      ),
      home: const AuthGateway(),
    );
  }
}

class AppConfig {
  // Android emulator: http://10.0.2.2/spendsmart_api
  // Real phone: use your computer's local IP, for example:
  // http://192.168.1.5/spendsmart_api
  static const String baseUrl = 'http://10.0.2.2/spendsmart_api';
}

class AuthGateway extends StatefulWidget {
  const AuthGateway({super.key});

  @override
  State<AuthGateway> createState() => _AuthGatewayState();
}

class _AuthGatewayState extends State<AuthGateway> {
  bool _showLogin = true;

  void _openHome(AppUser user) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeScreen(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _showLogin
        ? LoginScreen(
            onSignUpTap: () => setState(() => _showLogin = false),
            onLoggedIn: _openHome,
          )
        : RegisterScreen(
            onLoginTap: () => setState(() => _showLogin = true),
            onRegistered: _openHome,
          );
  }
}

class AppUser {
  const AppUser({
    required this.id,
    required this.username,
  });

  final int id;
  final String username;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: _asInt(json['id']),
      username: json['username']?.toString() ?? '',
    );
  }
}

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.type,
    required this.amount,
    required this.transactionDate,
    this.category,
    this.source,
    this.description,
  });

  final int id;
  final String type;
  final double amount;
  final String transactionDate;
  final String? category;
  final String? source;
  final String? description;

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: _asInt(json['id']),
      type: json['type']?.toString() ?? 'expense',
      amount: _asDouble(json['amount']),
      transactionDate: json['transaction_date']?.toString() ?? '',
      category: json['category']?.toString(),
      source: json['source']?.toString(),
      description: json['description']?.toString(),
    );
  }
}

class RewardItem {
  const RewardItem({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.pointsCost,
    required this.rewardType,
    required this.claimable,
  });

  final int id;
  final String slug;
  final String name;
  final String description;
  final int pointsCost;
  final String rewardType;
  final bool claimable;

  factory RewardItem.fromJson(Map<String, dynamic> json) {
    return RewardItem(
      id: _asInt(json['id']),
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      pointsCost: _asInt(json['points_cost']),
      rewardType: json['reward_type']?.toString() ?? '',
      claimable: json['claimable'] == true,
    );
  }
}

class RewardClaimItem {
  const RewardClaimItem({
    required this.id,
    required this.name,
    required this.rewardType,
    required this.pointsCost,
    required this.status,
    required this.notes,
    required this.claimedAt,
  });

  final int id;
  final String name;
  final String rewardType;
  final int pointsCost;
  final String status;
  final String notes;
  final String claimedAt;

  factory RewardClaimItem.fromJson(Map<String, dynamic> json) {
    return RewardClaimItem(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
      rewardType: json['reward_type']?.toString() ?? '',
      pointsCost: _asInt(json['points_cost']),
      status: json['status']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      claimedAt: json['claimed_at']?.toString() ?? '',
    );
  }
}

class ViolationItem {
  const ViolationItem({
    required this.id,
    required this.category,
    required this.periodType,
    required this.overspentAmount,
    required this.title,
    required this.reason,
    required this.suggestion,
    required this.impact,
    required this.status,
  });

  final int id;
  final String category;
  final String periodType;
  final double overspentAmount;
  final String title;
  final String reason;
  final String suggestion;
  final String impact;
  final String status;

  factory ViolationItem.fromJson(Map<String, dynamic> json) {
    return ViolationItem(
      id: _asInt(json['id']),
      category: json['category']?.toString() ?? '',
      periodType: json['period_type']?.toString() ?? '',
      overspentAmount: _asDouble(json['overspent_amount']),
      title: json['title']?.toString() ?? '',
      reason: json['reason']?.toString() ?? '',
      suggestion: json['suggestion']?.toString() ?? '',
      impact: json['impact']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

class DashboardData {
  const DashboardData({
    required this.income,
    required this.expense,
    required this.balance,
    required this.budget,
    required this.budgetExceeded,
    required this.warning,
    required this.totalPoints,
    required this.availablePoints,
    required this.spentPoints,
    required this.unlockedBadges,
    required this.violations,
    required this.rewards,
    required this.rewardClaims,
    required this.recentTransactions,
  });

  final double income;
  final double expense;
  final double balance;
  final double budget;
  final bool budgetExceeded;
  final String warning;
  final int totalPoints;
  final int availablePoints;
  final int spentPoints;
  final List<String> unlockedBadges;
  final List<ViolationItem> violations;
  final List<RewardItem> rewards;
  final List<RewardClaimItem> rewardClaims;
  final List<TransactionItem> recentTransactions;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] as Map<String, dynamic>? ?? {};
    final recent = json['recent_transactions'] as List<dynamic>? ?? [];
    final violations = json['violations'] as List<dynamic>? ?? [];
    final rewards = json['rewards'] as List<dynamic>? ?? [];
    final rewardClaims = json['reward_claims'] as List<dynamic>? ?? [];
    final unlockedBadges = summary['unlocked_badges'] as List<dynamic>? ?? [];
    return DashboardData(
      income: _asDouble(summary['income']),
      expense: _asDouble(summary['expense']),
      balance: _asDouble(summary['balance']),
      budget: _asDouble(summary['budget']),
      budgetExceeded: summary['budget_exceeded'] == true,
      warning: summary['warning']?.toString() ?? '',
      totalPoints: _asInt(summary['total_points']),
      availablePoints: _asInt(summary['available_points']),
      spentPoints: _asInt(summary['spent_points']),
      unlockedBadges: unlockedBadges.map((badge) => badge.toString()).toList(),
      violations: violations
          .map((item) => ViolationItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      rewards: rewards
          .map((item) => RewardItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      rewardClaims: rewardClaims
          .map((item) => RewardClaimItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      recentTransactions: recent
          .map((item) => TransactionItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ReportData {
  const ReportData({
    required this.range,
    required this.income,
    required this.expense,
    required this.balance,
    required this.startDate,
    required this.endDate,
  });

  final String range;
  final double income;
  final double expense;
  final double balance;
  final String startDate;
  final String endDate;

  factory ReportData.fromJson(Map<String, dynamic> json) {
    final report = json['report'] as Map<String, dynamic>? ?? {};
    return ReportData(
      range: report['range']?.toString() ?? 'monthly',
      income: _asDouble(report['income']),
      expense: _asDouble(report['expense']),
      balance: _asDouble(report['balance']),
      startDate: report['start_date']?.toString() ?? '',
      endDate: report['end_date']?.toString() ?? '',
    );
  }
}

class ApiResponse {
  const ApiResponse({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

class ApiService {
  static Uri _uri(String path, [Map<String, String>? queryParameters]) {
    return Uri.parse('${AppConfig.baseUrl}/$path').replace(
      queryParameters: queryParameters,
    );
  }

  static Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    try {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      throw Exception(decoded['message']?.toString() ?? 'Request failed.');
    } on FormatException {
      final normalized = response.body.replaceAll(RegExp(r'\s+'), ' ').trim();
      final preview = normalized.length > 80
          ? normalized.substring(0, 80)
          : normalized;

      throw Exception(
        'The app did not receive JSON from the server. '
        'Check AppConfig.baseUrl, make sure Apache/MySQL are running, and confirm '
        'that register.php exists in htdocs/spendsmart_api. '
        'Status: ${response.statusCode}. Response: $preview',
      );
    }
  }

  static Future<AppUser> register({
    required String username,
    required String password,
  }) async {
    final response = await http
        .post(
          _uri('register.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = await _handleResponse(response);
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  static Future<AppUser> login({
    required String username,
    required String password,
  }) async {
    final response = await http
        .post(
          _uri('login.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'username': username,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = await _handleResponse(response);
    return AppUser.fromJson(data['user'] as Map<String, dynamic>);
  }

  static Future<ApiResponse> saveTransaction({
    required int userId,
    required String type,
    required double amount,
    required String transactionDate,
    String? category,
    String? source,
    String? description,
  }) async {
    final response = await http
        .post(
          _uri('transactions.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'user_id': userId,
            'type': type,
            'amount': amount,
            'transaction_date': transactionDate,
            'category': category ?? '',
            'source': source ?? '',
            'description': description ?? '',
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = await _handleResponse(response);
    return ApiResponse(
      success: data['success'] == true,
      message: data['message']?.toString() ?? 'Saved.',
    );
  }

  static Future<ApiResponse> saveBudget({
    required int userId,
    required String monthKey,
    required double budgetAmount,
  }) async {
    final response = await http
        .post(
          _uri('budget.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'user_id': userId,
            'month_key': monthKey,
            'budget_amount': budgetAmount,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = await _handleResponse(response);
    return ApiResponse(
      success: data['success'] == true,
      message: data['message']?.toString() ?? 'Budget saved.',
    );
  }

  static Future<DashboardData> fetchDashboard(int userId) async {
    final response = await http
        .get(
          _uri('dashboard.php', {
            'user_id': '$userId',
            'month_key': currentMonthKey(),
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = await _handleResponse(response);
    return DashboardData.fromJson(data);
  }

  static Future<ApiResponse> claimReward({
    required int userId,
    required int rewardId,
  }) async {
    final response = await http
        .post(
          _uri('claim_reward.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'user_id': userId,
            'reward_id': rewardId,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = await _handleResponse(response);
    return ApiResponse(
      success: data['success'] == true,
      message: data['message']?.toString() ?? 'Reward claimed.',
    );
  }

  static Future<ReportData> fetchReport({
    required int userId,
    required String range,
  }) async {
    final response = await http
        .get(
          _uri('reports.php', {
            'user_id': '$userId',
            'range': range,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = await _handleResponse(response);
    return ReportData.fromJson(data);
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onSignUpTap,
    required this.onLoggedIn,
  });

  final VoidCallback onSignUpTap;
  final ValueChanged<AppUser> onLoggedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) {
      return;
    }

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showSnack('Please enter username and password.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await ApiService.login(
        username: username,
        password: password,
      );
      if (!mounted) {
        return;
      }
      widget.onLoggedIn(user);
    } catch (error) {
      _showSnack(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Log In',
      subtitle: 'Access your money tracker account.',
      alternateLabel: 'Need an account?',
      alternateAction: 'Sign Up',
      onAlternateTap: widget.onSignUpTap,
      buttonText: _isLoading ? 'Logging In...' : 'Log In',
      onSubmit: _submit,
      children: [
        AppTextField(
          controller: _usernameController,
          hintText: 'Username',
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _passwordController,
          hintText: 'Password',
          obscureText: true,
        ),
      ],
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onLoginTap,
    required this.onRegistered,
  });

  final VoidCallback onLoginTap;
  final ValueChanged<AppUser> onRegistered;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) {
      return;
    }

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showSnack('Please enter username and password.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = await ApiService.register(
        username: username,
        password: password,
      );
      if (!mounted) {
        return;
      }
      widget.onRegistered(user);
    } catch (error) {
      _showSnack(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Sign Up',
      subtitle: 'Create your SpendSmart account.',
      alternateLabel: 'Already have an account?',
      alternateAction: 'Log In',
      onAlternateTap: widget.onLoginTap,
      buttonText: _isLoading ? 'Creating...' : 'Sign Up',
      onSubmit: _submit,
      children: [
        AppTextField(
          controller: _usernameController,
          hintText: 'Username',
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _passwordController,
          hintText: 'Password',
          obscureText: true,
        ),
      ],
    );
  }
}

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.alternateLabel,
    required this.alternateAction,
    required this.onAlternateTap,
    required this.buttonText,
    required this.onSubmit,
    required this.children,
  });

  final String title;
  final String subtitle;
  final String alternateLabel;
  final String alternateAction;
  final VoidCallback onAlternateTap;
  final String buttonText;
  final VoidCallback onSubmit;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F7E50), Color(0xFF18A96A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 24,
                      offset: Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandHeader(),
                    const SizedBox(height: 24),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF133126),
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFF537166),
                          ),
                    ),
                    const SizedBox(height: 24),
                    ...children,
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: onSubmit,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF17945F),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                        ),
                        child: Text(buttonText),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(alternateLabel),
                        TextButton(
                          onPressed: onAlternateTap,
                          child: Text(alternateAction),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Tip: update AppConfig.baseUrl if you use a real device or a different XAMPP path.',
                      style: TextStyle(
                        color: Color(0xFF5A6B63),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.user,
  });

  final AppUser user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late Future<DashboardData> _dashboardFuture;
  late Future<ReportData> _reportFuture;
  String _reportRange = 'monthly';

  @override
  void initState() {
    super.initState();
    _reloadData();
  }

  void _reloadData() {
    _dashboardFuture = ApiService.fetchDashboard(widget.user.id);
    _reportFuture = ApiService.fetchReport(
      userId: widget.user.id,
      range: _reportRange,
    );
  }

  Future<void> _refresh() async {
    setState(_reloadData);
    await Future.wait([_dashboardFuture, _reportFuture]);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthGateway()),
      (route) => false,
    );
  }

  Future<void> _openTransactionDialog(String type) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => TransactionDialog(
        title: type == 'income' ? 'Add Income' : 'Add Expense',
        type: type,
        userId: widget.user.id,
      ),
    );

    if (saved == true && mounted) {
      await _refresh();
      _showMessage(
        type == 'income' ? 'Income added successfully.' : 'Expense added successfully.',
      );
    }
  }

  Future<void> _openBudgetDialog() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => BudgetDialog(userId: widget.user.id),
    );

    if (saved == true && mounted) {
      await _refresh();
      _showMessage('Budget updated successfully.');
    }
  }

  Future<void> _claimReward(RewardItem reward) async {
    try {
      final response = await ApiService.claimReward(
        userId: widget.user.id,
        rewardId: reward.id,
      );
      if (!mounted) {
        return;
      }
      await _refresh();
      _showMessage(response.message);
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardTab(
        user: widget.user,
        dashboardFuture: _dashboardFuture,
        onAddIncome: () => _openTransactionDialog('income'),
        onAddExpense: () => _openTransactionDialog('expense'),
        onSetBudget: _openBudgetDialog,
        onRefresh: _refresh,
      ),
      ReportsTab(
        reportFuture: _reportFuture,
        currentRange: _reportRange,
        onRangeChanged: (value) {
          setState(() {
            _reportRange = value;
            _reloadData();
          });
        },
        onRefresh: _refresh,
      ),
      QuickActionsTab(
        onAddIncome: () => _openTransactionDialog('income'),
        onAddExpense: () => _openTransactionDialog('expense'),
        onSetBudget: _openBudgetDialog,
      ),
      ProfileTab(
        username: widget.user.username,
        baseUrl: AppConfig.baseUrl,
        onLogout: _logout,
        dashboardFuture: _dashboardFuture,
        onRefresh: _refresh,
        onClaimReward: _claimReward,
      ),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTransactionDialog('expense'),
        backgroundColor: const Color(0xFF17945F),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: 'Reports'),
          NavigationDestination(icon: Icon(Icons.add_chart), label: 'Actions'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class DashboardTab extends StatelessWidget {
  const DashboardTab({
    super.key,
    required this.user,
    required this.dashboardFuture,
    required this.onAddIncome,
    required this.onAddExpense,
    required this.onSetBudget,
    required this.onRefresh,
  });

  final AppUser user;
  final Future<DashboardData> dashboardFuture;
  final VoidCallback onAddIncome;
  final VoidCallback onAddExpense;
  final VoidCallback onSetBudget;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: FutureBuilder<DashboardData>(
          future: dashboardFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Could not load dashboard.\n${snapshot.error.toString().replaceFirst('Exception: ', '')}',
                  ),
                ],
              );
            }

            final data = snapshot.data!;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF17945F),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: const Color(0xFFF5E9E4),
                            child: Text(
                              user.username.isNotEmpty
                                  ? user.username.substring(0, 1).toUpperCase()
                                  : 'U',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              user.username.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Icon(Icons.savings, color: Color(0xFFFFD466), size: 34),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SummaryMetric(label: 'Expenses', value: data.expense),
                          SummaryMetric(label: 'Income', value: data.income),
                          SummaryMetric(label: 'Balance', value: data.balance),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SummaryMetric(
                        label: 'Monthly Budget',
                        value: data.budget,
                        isWide: true,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SummaryMetric(
                            label: 'Available Points',
                            value: data.availablePoints.toDouble(),
                          ),
                          SummaryMetric(
                            label: 'Spent Points',
                            value: data.spentPoints.toDouble(),
                          ),
                          SummaryMetric(
                            label: 'Total Points',
                            value: data.totalPoints.toDouble(),
                          ),
                        ],
                      ),
                      if (data.budgetExceeded) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0x26FFFFFF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            data.warning,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ActionTile(
                        icon: Icons.add_card,
                        label: 'Add Income',
                        onTap: onAddIncome,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ActionTile(
                        icon: Icons.shopping_bag,
                        label: 'Add Expense',
                        onTap: onAddExpense,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ActionTile(
                  icon: Icons.wallet,
                  label: 'Set Monthly Budget',
                  onTap: onSetBudget,
                ),
                const SizedBox(height: 18),
                Text(
                  'Unlocked Badges',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                if (data.unlockedBadges.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Keep earning points to unlock your first badge.'),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: data.unlockedBadges
                        .map((badge) => BadgeChip(label: badge))
                        .toList(),
                  ),
                const SizedBox(height: 18),
                Text(
                  'Explainable Violations',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                if (data.violations.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No active spending violations right now.'),
                    ),
                  )
                else
                  ...data.violations.map((violation) => ViolationCard(violation: violation)),
                const SizedBox(height: 18),
                Text(
                  'Recent Transactions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                if (data.recentTransactions.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No transactions yet. Add income or expense to begin.'),
                    ),
                  )
                else
                  ...data.recentTransactions.map(
                    (item) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: item.type == 'income'
                              ? const Color(0xFFDDF6E8)
                              : const Color(0xFFFFE4E1),
                          child: Icon(
                            item.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward,
                            color: item.type == 'income'
                                ? const Color(0xFF17945F)
                                : const Color(0xFFD45A4C),
                          ),
                        ),
                        title: Text(item.category ?? item.source ?? 'Transaction'),
                        subtitle: Text(
                          '${item.transactionDate} - ${item.description ?? 'No description'}',
                        ),
                        trailing: Text(
                          '${item.type == 'income' ? '+' : '-'}${money(item.amount)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: item.type == 'income'
                                ? const Color(0xFF17945F)
                                : const Color(0xFFD45A4C),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ReportsTab extends StatelessWidget {
  const ReportsTab({
    super.key,
    required this.reportFuture,
    required this.currentRange,
    required this.onRangeChanged,
    required this.onRefresh,
  });

  final Future<ReportData> reportFuture;
  final String currentRange;
  final ValueChanged<String> onRangeChanged;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: FutureBuilder<ReportData>(
          future: reportFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Could not load reports.\n${snapshot.error.toString().replaceFirst('Exception: ', '')}',
                  ),
                ],
              );
            }

            final report = snapshot.data!;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'View Reports',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'daily', label: Text('Daily')),
                    ButtonSegment(value: 'weekly', label: Text('Weekly')),
                    ButtonSegment(value: 'monthly', label: Text('Monthly')),
                  ],
                  selected: {currentRange},
                  onSelectionChanged: (selection) {
                    onRangeChanged(selection.first);
                  },
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Report Period: ${report.startDate} to ${report.endDate}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),
                        ReportRow(label: 'Total Income', value: report.income),
                        ReportRow(label: 'Total Expenses', value: report.expense),
                        ReportRow(label: 'Remaining Balance', value: report.balance),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'This report is loaded from your MySQL data, so the values update whenever you save new income, expenses, or budget items.',
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class QuickActionsTab extends StatelessWidget {
  const QuickActionsTab({
    super.key,
    required this.onAddIncome,
    required this.onAddExpense,
    required this.onSetBudget,
  });

  final VoidCallback onAddIncome;
  final VoidCallback onAddExpense;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          ActionTile(
            icon: Icons.payments,
            label: 'Record Income',
            onTap: onAddIncome,
          ),
          const SizedBox(height: 12),
          ActionTile(
            icon: Icons.receipt_long,
            label: 'Record Expense',
            onTap: onAddExpense,
          ),
          const SizedBox(height: 12),
          ActionTile(
            icon: Icons.calendar_month,
            label: 'Set Monthly Budget',
            onTap: onSetBudget,
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Expense categories include Food, Bills, Travel, Shopping, Health, Education, and Other. You can enter any category that matches your needs.',
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Gamified rules: register earns 50 points, each income or expense earns 10 points, detailed entries earn 15 points, and setting a budget earns 25 points.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.username,
    required this.baseUrl,
    required this.onLogout,
    required this.dashboardFuture,
    required this.onRefresh,
    required this.onClaimReward,
  });

  final String username;
  final String baseUrl;
  final VoidCallback onLogout;
  final Future<DashboardData> dashboardFuture;
  final Future<void> Function() onRefresh;
  final Future<void> Function(RewardItem reward) onClaimReward;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: FutureBuilder<DashboardData>(
          future: dashboardFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(snapshot.error.toString().replaceFirst('Exception: ', '')),
                ],
              );
            }

            final data = snapshot.data!;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                username,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'logout') {
                                  onLogout();
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem<String>(
                                  value: 'logout',
                                  child: Text('Logout'),
                                ),
                              ],
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE6F6EE),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.person_outline,
                                      color: Color(0xFF17945F),
                                      size: 18,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Menu',
                                      style: TextStyle(
                                        color: Color(0xFF17945F),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 4),
                                    Icon(
                                      Icons.keyboard_arrow_down,
                                      color: Color(0xFF17945F),
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Available points: ${data.availablePoints}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        const Text('Backend connection'),
                        const SizedBox(height: 6),
                        Text(
                          baseUrl,
                          style: const TextStyle(
                            color: Color(0xFF17945F),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Claim Rewards',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                ...data.rewards.map(
                  (reward) => RewardCard(
                    reward: reward,
                    availablePoints: data.availablePoints,
                    onClaim: reward.claimable ? () => onClaimReward(reward) : null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Recent Claims',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 10),
                if (data.rewardClaims.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No reward claims yet.'),
                    ),
                  )
                else
                  ...data.rewardClaims.map((claim) => RewardClaimCard(claim: claim)),
                const SizedBox(height: 12),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'If the app cannot connect, make sure Apache and MySQL are running in XAMPP and that the API folder is inside htdocs/spendsmart_api.',
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class TransactionDialog extends StatefulWidget {
  const TransactionDialog({
    super.key,
    required this.title,
    required this.type,
    required this.userId,
  });

  final String title;
  final String type;
  final int userId;

  @override
  State<TransactionDialog> createState() => _TransactionDialogState();
}

class _TransactionDialogState extends State<TransactionDialog> {
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _sourceController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    _sourceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      _showSnack('Enter a valid amount.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final response = await ApiService.saveTransaction(
        userId: widget.userId,
        type: widget.type,
        amount: amount,
        transactionDate: formatDate(_selectedDate),
        category: widget.type == 'expense' ? _categoryController.text.trim() : null,
        source: widget.type == 'income' ? _sourceController.text.trim() : null,
        description: _descriptionController.text.trim(),
      );

      if (!mounted) {
        return;
      }

      _showSnack(response.message);
      Navigator.of(context).pop(true);
    } catch (error) {
      _showSnack(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              controller: _amountController,
              hintText: 'Amount',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            if (widget.type == 'expense') ...[
              AppTextField(
                controller: _categoryController,
                hintText: 'Category (Food, Bills, Travel, etc.)',
              ),
              const SizedBox(height: 12),
            ] else ...[
              AppTextField(
                controller: _sourceController,
                hintText: 'Income source (optional)',
              ),
              const SizedBox(height: 12),
            ],
            AppTextField(
              controller: _descriptionController,
              hintText: 'Description (optional)',
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Date'),
              subtitle: Text(formatDate(_selectedDate)),
              trailing: IconButton(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: Text(_isSaving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}

class BudgetDialog extends StatefulWidget {
  const BudgetDialog({
    super.key,
    required this.userId,
  });

  final int userId;

  @override
  State<BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<BudgetDialog> {
  final _budgetController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final budgetAmount = double.tryParse(_budgetController.text.trim());
    if (budgetAmount == null || budgetAmount <= 0) {
      _showSnack('Enter a valid monthly budget.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final response = await ApiService.saveBudget(
        userId: widget.userId,
        monthKey: currentMonthKey(),
        budgetAmount: budgetAmount,
      );

      if (!mounted) {
        return;
      }

      _showSnack(response.message);
      Navigator.of(context).pop(true);
    } catch (error) {
      _showSnack(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Monthly Budget'),
      content: AppTextField(
        controller: _budgetController,
        hintText: 'Budget amount',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: Text(_isSaving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F6EE),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            color: Color(0xFF17945F),
            size: 30,
          ),
        ),
        const SizedBox(width: 14),
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Color(0xFF113024),
            ),
            children: [
              TextSpan(text: 'Spend'),
              TextSpan(
                text: 'Smart',
                style: TextStyle(color: Color(0xFF17945F)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        filled: true,
        fillColor: const Color(0xFFF2F6F4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class SummaryMetric extends StatelessWidget {
  const SummaryMetric({
    super.key,
    required this.label,
    required this.value,
    this.isWide = false,
  });

  final String label;
  final double value;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isWide ? double.infinity : 92,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            money(value),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE6F6EE),
          child: Icon(icon, color: const Color(0xFF17945F)),
        ),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class ReportRow extends StatelessWidget {
  const ReportRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            money(value),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class BadgeChip extends StatelessWidget {
  const BadgeChip({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: const Icon(Icons.workspace_premium, size: 18, color: Color(0xFF17945F)),
      label: Text(label),
      backgroundColor: const Color(0xFFE6F6EE),
      side: BorderSide.none,
    );
  }
}

class ViolationCard extends StatelessWidget {
  const ViolationCard({
    super.key,
    required this.violation,
  });

  final ViolationItem violation;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFFFFF6F4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              violation.title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF8F3F34),
              ),
            ),
            const SizedBox(height: 8),
            Text(violation.reason),
            const SizedBox(height: 8),
            Text(violation.suggestion),
            const SizedBox(height: 8),
            Text(violation.impact),
          ],
        ),
      ),
    );
  }
}

class RewardCard extends StatelessWidget {
  const RewardCard({
    super.key,
    required this.reward,
    required this.availablePoints,
    required this.onClaim,
  });

  final RewardItem reward;
  final int availablePoints;
  final VoidCallback? onClaim;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reward.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text('${reward.pointsCost} pts'),
              ],
            ),
            const SizedBox(height: 8),
            Text(reward.description),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    availablePoints >= reward.pointsCost
                        ? 'Ready to claim'
                        : 'Need ${reward.pointsCost - availablePoints} more points',
                    style: TextStyle(
                      color: availablePoints >= reward.pointsCost
                          ? const Color(0xFF17945F)
                          : const Color(0xFF7A7A7A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: onClaim,
                  child: const Text('Claim'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class RewardClaimCard extends StatelessWidget {
  const RewardClaimCard({
    super.key,
    required this.claim,
  });

  final RewardClaimItem claim;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFE6F6EE),
          child: Icon(Icons.card_giftcard, color: Color(0xFF17945F)),
        ),
        title: Text(claim.name),
        subtitle: Text('${claim.status.toUpperCase()} - ${claim.notes}'),
        trailing: Text('${claim.pointsCost} pts'),
      ),
    );
  }
}

String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String currentMonthKey() {
  final now = DateTime.now();
  final month = now.month.toString().padLeft(2, '0');
  return '${now.year}-$month';
}

String money(double value) => value.toStringAsFixed(2);

double _asDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

int _asInt(dynamic value) {
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
