import 'package:equatable/equatable.dart';

/// =======================================================
/// Base Event
/// =======================================================
abstract class SharedAccessEvent extends Equatable {
  const SharedAccessEvent();

  @override
  List<Object?> get props => [];
}

// -----------------------------
// TRUSTED USER → ENTER CODE
// -----------------------------
class SubmitInvitationCode extends SharedAccessEvent {
  final String code;
  final String trustedUserId;

  const SubmitInvitationCode({required this.code, required this.trustedUserId});

  @override
  List<Object?> get props => [code, trustedUserId];
}

// -----------------------------
// ELDERLY → GENERATE CODE
// -----------------------------
class GenerateCodeRequested extends SharedAccessEvent {
  final String elderlyUserId;

  const GenerateCodeRequested({required this.elderlyUserId});

  @override
  List<Object?> get props => [elderlyUserId];
}

// -----------------------------
// ELDERLY → LOAD TRUSTED USERS
// -----------------------------
class LoadTrustedUsers extends SharedAccessEvent {
  final String elderlyUserId;

  const LoadTrustedUsers({required this.elderlyUserId});

  @override
  List<Object?> get props => [elderlyUserId];
}

// -----------------------------
// ELDERLY → REMOVE TRUSTED USER
// -----------------------------
class RemoveTrustedUserRequested extends SharedAccessEvent {
  final String elderlyUserId;
  final String trustedUserId;
  final String userName;

  const RemoveTrustedUserRequested({
    required this.elderlyUserId,
    required this.trustedUserId,
    required this.userName,
  });

  @override
  List<Object?> get props => [elderlyUserId, trustedUserId, userName];
}

// -----------------------------
// ELDERLY → LOAD ACTIVE INVITATION CODE
// -----------------------------
class LoadActiveInvitationCode extends SharedAccessEvent {
  final String elderlyUserId;

  const LoadActiveInvitationCode(this.elderlyUserId);

  @override
  List<Object?> get props => [elderlyUserId];
}

// =============================
// TRUSTED USER → LOAD ALERTS 🔔
// =============================
class LoadTrustedUserAlerts extends SharedAccessEvent {
  final String trustedUserId;

  const LoadTrustedUserAlerts({required this.trustedUserId});

  @override
  List<Object?> get props => [trustedUserId];
}
