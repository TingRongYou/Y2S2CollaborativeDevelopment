// lib/src/routes/app_routes.dart

class AppRoutes {
  // ---------------- AUTH ----------------
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';

  // ---------------- USER ----------------
  static const home = '/home';
  static const profile = '/profile';
  static const settings = '/settings';
  static const changePassword = '/change-password';

  // ---------------- FINANCIAL ----------------
  static const financialAccount = '/financial-account';
  static const notificationSettings = '/notification-settings';
  static const manageCard = '/manage-card';
  static const transactionLimit = '/transaction-limit';
  static const financialPlanning = '/financial-planning'; //ADD THIS  

  // ---------------- TRANSACTIONS ----------------
  static const transactions = '/transactions';
  static const addTransaction = '/add-transaction';

  // ---------------- SHARED ACCESS ----------------
  static const sharedAccessDashboard = '/shared-access';
  static const generateInvitationCode = '/generate-invitation-code';
  static const enterInvitationCode = '/enter-invitation-code';
  static const trustedUsers = '/trusted-users';
  static const trustedDashboard = '/trusted-dashboard';
  static const spendingSummary = '/spending-summary';
  static const alerts = '/alerts';
  static const recommendBudget = '/recommend-budget';
  static const sharedAccessRoleSelection = '/shared-access/role-selection';

  // ---------------- COGNITIVE GAME ----------------
  static const String cognitiveGame = '/cognitive-game';

  // ---------------- LEGAL ----------------
  static const terms = '/terms';

  // ----------------OPTIMIZATION-----------
  static const String budgetDashboard = '/budget-dashboard'; // This fixes your error
  static const String weeklyReport = '/weekly-report';
  static const String subscriptionList = '/subscription-list';
  static const String financialGoals = '/financial-goals';
  static const String newGoal = '/new-goal';
}
