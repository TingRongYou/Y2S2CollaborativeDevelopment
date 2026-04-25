import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'src/routes/app_routes.dart';

// ========================= USER =========================
import 'src/features/user/domain/factories/user_factory.dart';
import 'src/features/user/data/repositories/firestore_user_repository.dart';
import 'src/features/user/data/repositories/firestore_auth_repository.dart';
import 'src/features/user/presentation/state/user_bloc.dart';
import 'src/features/user/presentation/auth/auth_bloc.dart';

// ===================== SHARED ACCESS ====================
import 'src/features/shared_access/presentation/bloc/shared_access/shared_access_bloc.dart';
import 'src/features/shared_access/data/repositories/shared_access_repository_impl.dart';
import 'src/features/shared_access/domain/repositories/shared_access_repository.dart';
import 'src/features/shared_access/application/usecases/generate_invitation_code.dart';
import 'src/features/shared_access/presentation/di/shared_access_setup.dart';
import 'src/features/shared_access/presentation/pages/shared_access_role_selection_page.dart';
import 'src/features/shared_access/presentation/pages/add_transaction_page.dart';
import 'src/features/shared_access/presentation/pages/transaction_page.dart';
import 'src/features/shared_access/domain/services/alert_service.dart';
import 'src/features/shared_access/domain/observer/alert_notifier.dart';
import 'src/features/shared_access/application/usecases/notify_spending_alert.dart';

// ===================== TRANSACTIONS =====================
import 'src/features/shared_access/presentation/bloc/transaction/transaction_bloc.dart';
import 'src/features/user/data/datasources/transaction_remote_datasource.dart';
import 'src/features/shared_access/data/repositories/transaction_repository.dart';

// ================= FINANCIAL ACCOUNT ====================
import 'src/features/shared_access/presentation/bloc/financial/financial_account_bloc.dart';
import 'src/features/shared_access/data/repositories/firestore_financial_account_repository.dart';

// ================= RECOMMENDATION =======================
import 'src/features/shared_access/presentation/bloc/recommendation/recommendation_bloc.dart';

// ================= COGNITIVE GAME =======================
import 'src/features/cognitive_game/presentation/bloc/game_bloc.dart';
import 'src/features/cognitive_game/data/repositories/firestore_game_repository.dart';
import 'src/features/cognitive_game/data/datasources/game_remote_datasource.dart';
import 'src/features/cognitive_game/presentation/pages/cognitive_hub_page.dart';

// ================= AUTH PAGES ===========================
import 'src/features/user/presentation/auth/pages/sign_in_page.dart';
import 'src/features/user/presentation/auth/pages/sign_up_page.dart';
import 'src/features/user/presentation/auth/pages/forgot_password_page.dart';

// ================= USER PAGES ===========================
import 'src/features/user/presentation/pages/home_page.dart';
import 'src/features/user/presentation/pages/profile_page.dart';
import 'src/features/user/presentation/pages/settings_page.dart';
import 'src/features/user/presentation/pages/change_password_page.dart';
import 'src/features/user/presentation/pages/financial_account_page.dart';
import 'src/features/user/presentation/pages/notification_settings_page.dart';
import 'src/features/user/presentation/pages/manage_card_page.dart';
import 'src/features/user/presentation/pages/transaction_limit_page.dart';
import 'src/features/user/presentation/pages/terms_page.dart';

// ================= FINANCIAL OPTIMIZATION ===============
import 'src/features/financial optimization/presentation/screens/weekly_report_screen.dart';
import 'src/features/financial optimization/presentation/screens/budget_dashboard_screen.dart';
import 'src/features/financial optimization/presentation/screens/subscription_list_screen.dart';
import 'src/features/financial optimization/presentation/screens/financial_goals_screen.dart';
import 'src/features/financial optimization/presentation/screens/new_goal_screen.dart';
import 'src/features/financial optimization/presentation/bloc/financial_optimization_bloc.dart';
import 'src/features/financial optimization/data/repositories/firestore_financial_repository.dart';

// ================= FINANCIAL PLANNING ===================
import 'src/features/planning/presentation/pages/financial_home_page.dart';
import 'src/features/planning/domain/facade/financial_analysis_facade.dart';
import 'src/features/planning/application/financial_bloc/financial_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;
    final firebaseAuth = FirebaseAuth.instance;
    final userFactory = ConcreteUserFactory();

    final userRepository = FirestoreUserRepository(
      firestore: firestore,
      factory: userFactory,
    );

    final authRepository = FirebaseAuthRepository(
      firebaseAuth: firebaseAuth,
      firestore: firestore,
      factory: userFactory,
    );

    // 🔥 SINGLE SHARED REPOSITORY INSTANCE
    final SharedAccessRepository sharedAccessRepository =
        SharedAccessRepositoryImpl(firestore: firestore);

    // 🔔 ALERT NOTIFIER (OBSERVER SUBJECT)
    final alertNotifier = AlertNotifier();

    // 🚨 ALERT SERVICE (SOS + Suspicious)
    final alertService = AlertService(
      notifier: alertNotifier,
      repository: sharedAccessRepository,
    );

    // 💰 SPENDING ALERT USE CASE (Option B)
    final notifySpendingAlert = NotifySpendingAlert(
      repository: sharedAccessRepository,
      notifier: alertNotifier,
    );

    final generateInvitationCode = GenerateInvitationCode(
      sharedAccessRepository,
    );

    final sharedAccessBloc = SharedAccessBloc(
      generateInvitationCode: generateInvitationCode,
      repository: sharedAccessRepository,
    );

    final transactionDataSource = TransactionRemoteDataSource(firestore);
    final financialRepository = FirestoreFinancialRepository();

    return MultiProvider(
      providers: [
        // ================= CORE PROVIDERS =================
        Provider<SharedAccessRepository>.value(value: sharedAccessRepository),
        Provider<AlertNotifier>.value(value: alertNotifier),
        Provider<AlertService>.value(value: alertService),
        Provider<NotifySpendingAlert>.value(value: notifySpendingAlert),

        Provider<SharedAccessSetup>(
          create: (_) => SharedAccessSetup(repository: sharedAccessRepository),
        ),

        RepositoryProvider<FirestoreFinancialAccountRepository>(
          create: (_) =>
              FirestoreFinancialAccountRepository(firestore: firestore),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          // ================= AUTH =================
          BlocProvider<AuthBloc>(
            create: (_) => AuthBloc(authRepository: authRepository),
          ),

          BlocProvider<UserBloc>(
            create: (_) => UserBloc(
              userRepository: userRepository,
              authRepository: authRepository,
            ),
          ),

          // ================= FINANCIAL ACCOUNT =================
          BlocProvider<FinancialAccountBloc>(
            create: (context) => FinancialAccountBloc(
              repository: context.read<FirestoreFinancialAccountRepository>(),
            ),
          ),

          // ================= TRANSACTIONS =================
          BlocProvider<TransactionBloc>(
            create: (context) => TransactionBloc(
              TransactionRepository(transactionDataSource),
              notifySpendingAlert: context.read<NotifySpendingAlert>(),
            ),
          ),

          // ================= SHARED ACCESS =================
          BlocProvider<SharedAccessBloc>.value(value: sharedAccessBloc),

          // ================= RECOMMENDATION =================
          BlocProvider<RecommendationBloc>(
            create: (_) =>
                RecommendationBloc(firestore: firestore, auth: firebaseAuth),
          ),

          // ================= FINANCIAL OPTIMIZATION =================
          BlocProvider<FinancialOptimizationBloc>(
            create: (_) => FinancialOptimizationBloc(financialRepository),
          ),

          // ================= COGNITIVE GAME =================
          BlocProvider<GameBloc>(
            create: (_) => GameBloc(
              FirestoreGameRepository(GameRemoteDataSource(firestore)),
            ),
          ),

          // ================= FINANCIAL PLANNING =================
          BlocProvider<FinancialBloc>(
            create: (_) {
              final facade = FinancialAnalysisFacade(
                repository: transactionDataSource,
              );
              return FinancialBloc(facade: facade)
                ..add(LoadFinancialDashboard());
            },
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FinGuard',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          ),
          initialRoute: AppRoutes.signIn,
          routes: {
            AppRoutes.signIn: (_) => const SignInPage(),
            AppRoutes.signUp: (_) => const SignUpPage(),
            AppRoutes.forgotPassword: (_) => const ForgotPasswordPage(),
            AppRoutes.home: (_) => const HomePage(),
            AppRoutes.profile: (_) => const ProfilePage(),
            AppRoutes.settings: (_) => const SettingsPage(),
            AppRoutes.changePassword: (_) => const ChangePasswordPage(),
            AppRoutes.financialAccount: (_) => const FinancialAccountPage(),
            AppRoutes.notificationSettings: (_) =>
                const NotificationSettingsPage(),
            AppRoutes.manageCard: (_) => const ManageCardPage(),
            AppRoutes.transactionLimit: (_) => const TransactionLimitPage(),
            AppRoutes.transactions: (_) => const TransactionsPage(),
            AppRoutes.addTransaction: (_) => const AddTransactionPage(),
            AppRoutes.financialPlanning: (_) => const FinancialHomePage(),
            AppRoutes.sharedAccessRoleSelection: (_) =>
                const SharedAccessRoleSelectionPage(),
            AppRoutes.terms: (_) => const TermsPage(),
            AppRoutes.budgetDashboard: (_) => const BudgetDashboardScreen(),
            AppRoutes.weeklyReport: (_) => const WeeklyReportScreen(),
            AppRoutes.subscriptionList: (_) => const SubscriptionListScreen(),
            AppRoutes.financialGoals: (_) => const FinancialGoalsScreen(),
            AppRoutes.newGoal: (_) => const NewGoalScreen(),
            '/cognitive-game': (_) => const CognitiveHubPage(),
          },
        ),
      ),
    );
  }
}
