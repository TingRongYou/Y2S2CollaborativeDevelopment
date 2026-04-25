import 'dart:async';
import 'package:finguard/src/features/financial%20optimization/data/repositories/firestore_financial_repository.dart';
import 'package:finguard/src/features/shared_access/presentation/bloc/transaction/transaction_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../routes/app_routes.dart';
import '../state/user_bloc.dart';
import '../state/user_state.dart';
import '../state/user_event.dart';
import '../../../shared_access/presentation/pages/alerts_page.dart';
import '../../../shared_access/presentation/bloc/transaction/transaction_state.dart';
import '../../../shared_access/presentation/bloc/financial/financial_account_bloc.dart';
import '../../../shared_access/presentation/bloc/financial/financial_account_event.dart';
import '../../../shared_access/presentation/bloc/financial/financial_account_state.dart';
import '../../../shared_access/presentation/bloc/transaction/transaction_bloc.dart';
import '../../../shared_access/presentation/bloc/shared_access/shared_access_bloc.dart';
import '../../../shared_access/presentation/bloc/shared_access/shared_access_state.dart';
import '../../../shared_access/presentation/bloc/shared_access/shared_access_event.dart';
import '../../../shared_access/presentation/pages/add_transaction_page.dart';
import '../../../shared_access/domain/services/alert_service.dart';
import '../widgets/icon_mapper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late final StreamSubscription _userSubscription;
  bool _dataLoaded = false;

  @override
  void initState() {
    super.initState();

    // 1️⃣ Load current logged-in user
    context.read<UserBloc>().add(LoadCurrentUser());

    // 2️⃣ Listen for user load → then load dependent data ONCE
    _userSubscription = context.read<UserBloc>().stream.listen((state) {
      if (state is UserLoaded && !_dataLoaded) {
        _dataLoaded = true;

        final user = state.user;
        final accountId = user.financeAccountId.trim();

        // 🔐 Load financial account (if exists)
        if (accountId.isNotEmpty) {
          context.read<FinancialAccountBloc>().add(
            LoadFinancialAccount(accountId),
          );
        }

        // 💸 Load transactions
        context.read<TransactionBloc>().add(LoadTransactions(user.userId));

        // 🚨 Load trusted users (controls SOS visibility)
        context.read<SharedAccessBloc>().add(
          LoadTrustedUsers(elderlyUserId: user.userId),
        );
      }
    });
  }

  @override
  void dispose() {
    _userSubscription.cancel();
    super.dispose();
  }

  // ----------------- NAVIGATION -----------------
  void _onNavTap(int index) {
    if (index == _selectedIndex) return;

    setState(() => _selectedIndex = index);

    if (index == 1) {
      Navigator.pushReplacementNamed(context, "/profile");
    } else if (index == 2) {
      Navigator.pushReplacementNamed(context, "/settings");
    }
  }

  // ============================================================
  // BUILD UI
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ====================================================
          // 🚨 SOS BUTTON — NOW TRIGGERS REAL ALERT
          // ====================================================
          BlocBuilder<SharedAccessBloc, SharedAccessState>(
            builder: (context, state) {
              // ❌ Hide SOS if no trusted users
              if (state is TrustedUsersLoaded && state.users.isEmpty) {
                return const SizedBox.shrink();
              }

              // ❌ Hide while loading / initial
              if (state is SharedAccessLoading ||
                  state is SharedAccessInitial) {
                return const SizedBox.shrink();
              }

              // ✅ SHOW SOS when trusted users exist
              return FloatingActionButton(
                heroTag: "sos_fab",
                backgroundColor: Colors.red,
                onPressed: () {
                  final userState = context.read<UserBloc>().state;
                  if (userState is! UserLoaded) return;

                  context.read<AlertService>().notifyEmergency(
                    elderlyUserId: userState.user.userId,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("🚨 Emergency alert sent to trusted users"),
                      backgroundColor: Colors.red,
                    ),
                  );
                },

                child: const Icon(Icons.sos, color: Colors.white),
              );
            },
          ),

          const SizedBox(height: 14),

          // ➕ EXISTING ADD TRANSACTION (UNCHANGED)
          FloatingActionButton(
            heroTag: "add_txn_fab",
            backgroundColor: Colors.deepPurple,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RepositoryProvider(
                    create: (_) => FirestoreFinancialRepository(
                      firestore: FirebaseFirestore.instance,
                      auth: FirebaseAuth.instance,
                    ),
                    child: const AddTransactionPage(),
                  ),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
        ],
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        selectedItemColor: Colors.deepPurple,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: "Profile",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: "Settings",
          ),
        ],
      ),

      body: BlocBuilder<UserBloc, UserState>(
        builder: (context, userState) {
          if (userState is UserLoading || userState is UserInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (userState is UserError) {
            return Center(child: Text("Error: ${userState.message}"));
          }

          if (userState is! UserLoaded) {
            return const Center(child: Text("Unexpected state"));
          }

          final user = userState.user;

          return CustomScrollView(
            slivers: [
              _buildSliverHeader(user.name),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(child: _buildFinanceCardSection()),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(child: _buildQuickActionsSection()),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(child: _buildSpendingSummarySection()),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(child: _buildRecentTransactionsSection()),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(child: _buildNewsTipsSection()),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // HEADER BAR
  // ============================================================
  SliverAppBar _buildSliverHeader(String userName) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 200,
      elevation: 0,
      backgroundColor: Colors.deepPurple,

      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final isCollapsed = constraints.maxHeight <= kToolbarHeight + 40;

          final header = AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isCollapsed
                    ? [Colors.deepPurple, Colors.deepPurpleAccent]
                    : [Colors.deepPurple, const Color(0xFF7E57C2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // 🌟 Soft glow (only when expanded)
                if (!isCollapsed)
                  Positioned(
                    top: -60,
                    right: -60,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),

                FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
                  title: isCollapsed
                      ? Text(
                          "Hi, $userName 👋",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        )
                      : null,

                  background: Padding(
                    padding: const EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 40,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  Navigator.pushNamed(context, "/profile"),
                              child: CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.white.withOpacity(0.15),
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Welcome back,",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.75),
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    userName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                Navigator.pushNamed(context, AppRoutes.alerts);
                              },
                              child: Stack(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.notifications_none),
                                    onPressed: () {
                                      final trustedUserId = FirebaseAuth
                                          .instance
                                          .currentUser!
                                          .uid;

                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AlertsPage(
                                            trustedUserId: trustedUserId,
                                          ),
                                        ),
                                      );
                                    },
                                  ),

                                  // 🔴 UNREAD ALERT INDICATOR (REAL-TIME)
                                  Positioned(
                                    right: 10,
                                    top: 10,
                                    child: StreamBuilder<QuerySnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection("alerts")
                                          .where(
                                            "trustedUserIds",
                                            arrayContains: FirebaseAuth
                                                .instance
                                                .currentUser!
                                                .uid,
                                          )
                                          .where("isRead", isEqualTo: false)
                                          .limit(1)
                                          .snapshots(),
                                      builder: (context, snapshot) {
                                        // No unread alerts → no dot
                                        if (!snapshot.hasData ||
                                            snapshot.data!.docs.isEmpty) {
                                          return const SizedBox.shrink();
                                        }

                                        // 🔴 Show dot if at least 1 unread alert
                                        return Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Opacity(
                          opacity: 0.75,
                          child: Text(
                            "Your financial snapshot is ready.",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );

          // ✅ Clip ONLY when expanded
          return isCollapsed
              ? header
              : ClipPath(clipper: BottomCurveClipper(), child: header);
        },
      ),
    );
  }

  // ============================================================
  // FINANCIAL CARD
  // ============================================================
  Widget _buildFinanceCardSection() {
    return BlocBuilder<FinancialAccountBloc, FinancialAccountState>(
      builder: (context, state) {
        if (state is FinancialAccountLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is FinancialAccountError) {
          return const Center(child: Text("Error loading account"));
        }

        if (state is! FinancialAccountLoaded) {
          return const SizedBox.shrink();
        }

        final account = state.account;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF5A3DF5),
                  Color(0xFF7654F1),
                  Color(0xFF9678FF),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TOP ROW → CARD TIER + LOGO
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      account.cardTier,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(
                      Icons.credit_card,
                      color: Colors.white,
                      size: 34,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // CARD NUMBER
                Text(
                  account.cardNumber,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 18),

                // BALANCE ROW
                Text(
                  "Current Balance",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "RM ${account.balance.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 14),

                // FOOTER LABEL
                Row(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: Colors.white.withOpacity(0.8),
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Protected by FinGuard Secure Shield",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================
  Widget _buildQuickActionsSection() {
    final items = [
      _FeatureItem(
        "Shared Access",
        Icons.group,
        AppRoutes.sharedAccessRoleSelection,
        subtitle: "Manage trusted users",
        backgroundColor: const Color(0xFFE3F2FD),
        iconColor: const Color(0xFF1565C0),
      ),

      _FeatureItem(
        "Financial Planning",
        Icons.assignment,
        AppRoutes.financialPlanning,
        subtitle: "Plan your budget",
        backgroundColor: const Color(0xFFFFF3E0),
        iconColor: const Color(0xFFEF6C00),
      ),
      _FeatureItem(
        "Financial Optimization",
        Icons.trending_up,
        AppRoutes.budgetDashboard,
        subtitle: "Optimize your spending",
        backgroundColor: const Color(0xFFFFEBEE),
        iconColor: const Color(0xFFC62828),
        badgeCount: 0,
      ),

      // ✅ UPDATED: Points to your new Cognitive Game route
      _FeatureItem(
        "Financial Learning",
        Icons.psychology,
        '/cognitive-game', // 👈 CHANGED THIS from /settings
        subtitle: "Cognitive games & tips",
        backgroundColor: const Color(0xFFE8F5E9),
        iconColor: const Color(0xFF2E7D32),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 1.25,
        ),
        itemBuilder: (context, index) {
          final item = items[index];

          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 350 + index * 100),
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.pushNamed(context, item.route),
              child: Container(
                decoration: BoxDecoration(
                  color: item.backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Stack(
                  children: [
                    // BADGE (unchanged)
                    if (item.badgeCount != null)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item.badgeCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                    // ✅ CENTERED CONTENT
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(item.icon, color: item.iconColor, size: 34),

                          const SizedBox(height: 12),

                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),

                          if (item.subtitle != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              item.subtitle!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNewsTipsSection() {
    final items = [
      "Avoid phone scams targeting seniors.",
      "Set spending limits and stay protected.",
      "Share account access safely with trusted contacts.",
      "Monitor your weekly expenses for better planning.",
    ];

    return SizedBox(
      height: 150,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final text = items[index];

          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 260,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shield_outlined,
                    color: Colors.deepPurple,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentTransactionsSection() {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        if (state is TransactionLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is TransactionError) {
          return const Center(child: Text("Failed to load transactions"));
        }

        if (state is! TransactionLoaded) {
          return const SizedBox.shrink();
        }

        final transactions = state.transactions;

        if (transactions.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔹 HEADER WITH ADD BUTTON
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Recent Transactions",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.add_circle,
                          color: Colors.deepPurple,
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.addTransaction,
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // 🔹 EMPTY MESSAGE
                  const Text(
                    "No transactions yet.",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        // ✅ SHOW ONLY FIRST 4
        final recentTransactions = transactions.take(4).toList();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------------- HEADER ----------------
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Recent Transactions",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle,
                        color: Colors.deepPurple,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RepositoryProvider(
                              create: (_) => FirestoreFinancialRepository(
                                firestore: FirebaseFirestore.instance,
                                auth: FirebaseAuth.instance,
                              ),
                              child: const AddTransactionPage(),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ---------------- TRANSACTIONS (MAX 4) ----------------
                ...recentTransactions.map((t) {
                  final isNegative = t.amount < 0;
                  final amountText =
                      "${isNegative ? '-' : '+'} RM ${t.amount.abs().toStringAsFixed(2)}";

                  return Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              mapTransactionIcon(t.icon),
                              size: 22,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(width: 14),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  t.subtitle,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            amountText,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isNegative ? Colors.red : Colors.green,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),
                    ],
                  );
                }),

                const Divider(),

                // ---------------- VIEW ALL ----------------
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/transactions');
                    },
                    child: const Text(
                      "View all transactions",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpendingSummarySection() {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, tState) {
        if (tState is TransactionLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (tState is TransactionError) {
          return Center(child: Text("Failed to load weekly spending"));
        }

        if (tState is! TransactionLoaded) {
          return const SizedBox.shrink();
        }

        final transactions = tState.transactions;

        // -----------------------------
        // 1. Prepare weekly values
        // -----------------------------
        final List<double> dailyTotals = List.filled(7, 0);

        for (var t in transactions) {
          if (t.amount < 0) {
            int weekday = t.timestamp.weekday; // Monday = 1, Sunday = 7
            dailyTotals[weekday - 1] += t.amount.abs();
          }
        }

        // Max for bar height
        final maxValue = dailyTotals.isEmpty
            ? 1
            : dailyTotals.reduce((a, b) => a > b ? a : b);

        final totalWeek = dailyTotals.reduce((a, b) => a + b);

        final days = ["M", "T", "W", "T", "F", "S", "S"];

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Weekly Spending Summary",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),

                Text(
                  "Your spending activity for the week",
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),

                const SizedBox(height: 20),

                //---------------- BAR CHART ----------------//
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (i) {
                      final double barHeight = maxValue == 0
                          ? 0
                          : (dailyTotals[i] / maxValue) * 90;

                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: barHeight),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOut,
                              builder: (context, value, child) {
                                return Container(
                                  height: value,
                                  width: 12,
                                  decoration: BoxDecoration(
                                    color: Colors.deepPurple,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 6),
                            Text(
                              days[i],
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 16),

                //---------------- TOTAL FOOTER ----------------//
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Total this week:",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      "RM ${totalWeek.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------
class _FeatureItem {
  final String title;
  final String? subtitle;
  final IconData icon;
  final String route;

  final Color backgroundColor;
  final Color iconColor;
  final int? badgeCount; // null = no badge

  _FeatureItem(
    this.title,
    this.icon,
    this.route, {
    this.subtitle,
    this.backgroundColor = const Color(0xFFF3E5F5),
    this.iconColor = const Color(0xFF6A1B9A),
    this.badgeCount,
  });
}

class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
