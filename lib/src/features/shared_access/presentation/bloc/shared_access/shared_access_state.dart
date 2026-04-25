// lib/src/features/shared_access/presentation/bloc/shared_access_state.dart

import 'package:equatable/equatable.dart';
import '../../../domain/entities/alert.dart';

// =======================================================
// BASE STATE
// =======================================================
abstract class SharedAccessState extends Equatable {
  const SharedAccessState();

  @override
  List<Object?> get props => [];
}

// =======================================================
// COMMON STATES
// =======================================================
class SharedAccessInitial extends SharedAccessState {
  const SharedAccessInitial();
}

class SharedAccessLoading extends SharedAccessState {
  const SharedAccessLoading();
}

class SharedAccessError extends SharedAccessState {
  final String message;

  const SharedAccessError(this.message);

  @override
  List<Object?> get props => [message];
}

// =======================================================
// INVITATION CODE STATES
// =======================================================
class InvitationCodeGenerated extends SharedAccessState {
  final String code;
  final DateTime expiresAt;
  final DateTime issuedAt;

  InvitationCodeGenerated({required this.code, required this.expiresAt})
    : issuedAt = DateTime.now();

  @override
  List<Object?> get props => [code, expiresAt, issuedAt];
}

// =======================================================
// LINK SUCCESS
// =======================================================
class SharedAccessLinked extends SharedAccessState {
  final String elderlyUserId;
  final String elderlyUserName;
  final int? age;
  final String? relationship;

  const SharedAccessLinked({
    required this.elderlyUserId,
    required this.elderlyUserName,
    this.age,
    this.relationship,
  });

  @override
  List<Object?> get props => [
    elderlyUserId,
    elderlyUserName,
    age,
    relationship,
  ];
}

// =======================================================
// UI MODEL
// =======================================================
class TrustedUserView extends Equatable {
  final String userId;
  final String name;
  final String phone;

  const TrustedUserView({
    required this.userId,
    required this.name,
    required this.phone,
  });

  @override
  List<Object?> get props => [userId, name, phone];
}

// =======================================================
// ✅ TRUSTED USERS LOADED (FIXED)
// =======================================================
class TrustedUsersLoaded extends SharedAccessState {
  final List<TrustedUserView> users;

  /// 🔥 Controls SOS visibility
  final bool hasTrustedUsers;

  const TrustedUsersLoaded(this.users, {required this.hasTrustedUsers});

  @override
  List<Object?> get props => [users, hasTrustedUsers];
}

// =======================================================
// TRUSTED USER REMOVED
// =======================================================
class TrustedUserRemoved extends SharedAccessState {
  final String userName;

  const TrustedUserRemoved(this.userName);

  @override
  List<Object?> get props => [userName];
}

// =======================================================
// ALERT STATES
// =======================================================
class TrustedUserAlertsLoading extends SharedAccessState {
  const TrustedUserAlertsLoading();
}

class TrustedUserAlertsLoaded extends SharedAccessState {
  final List<Alert> alerts;

  const TrustedUserAlertsLoaded(this.alerts);

  @override
  List<Object?> get props => [alerts];
}

class TrustedUserAlertsError extends SharedAccessState {
  final String message;

  const TrustedUserAlertsError(this.message);

  @override
  List<Object?> get props => [message];
}
