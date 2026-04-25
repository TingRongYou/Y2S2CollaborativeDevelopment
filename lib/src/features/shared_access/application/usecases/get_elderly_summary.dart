// lib/src/features/shared_access/application/usecases/get_elderly_summary.dart

import '../../domain/repositories/shared_access_repository.dart';

class ElderlySummary {
  final String elderlyUserId;
  final String elderlyName;
  final int trustedUsersCount;
  final int alertsCountLast30Days;

  const ElderlySummary({
    required this.elderlyUserId,
    required this.elderlyName,
    required this.trustedUsersCount,
    required this.alertsCountLast30Days,
  });
}

class GetElderlySummary {
  final SharedAccessRepository _repository;

  GetElderlySummary(this._repository);

  /// Trusted user loads summary of an elderly user they are linked to (view-only).
  Future<ElderlySummary> call({required String elderlyUserId}) async {
    final elderlyName = await _repository.getElderlyName(elderlyUserId);

    final trustedUsers = await _repository.getTrustedUsers(elderlyUserId);

    final alertsCount = await _repository.countAlerts(
      elderlyUserId: elderlyUserId,
      since: DateTime.now().subtract(const Duration(days: 30)),
    );

    return ElderlySummary(
      elderlyUserId: elderlyUserId,
      elderlyName: elderlyName,
      trustedUsersCount: trustedUsers.length,
      alertsCountLast30Days: alertsCount,
    );
  }
}
