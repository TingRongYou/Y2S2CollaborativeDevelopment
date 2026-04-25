import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../application/usecases/generate_invitation_code.dart';
import '../../../domain/repositories/shared_access_repository.dart';

import 'shared_access_event.dart';
import 'shared_access_state.dart';

class SharedAccessBloc extends Bloc<SharedAccessEvent, SharedAccessState> {
  final GenerateInvitationCode generateInvitationCode;
  final SharedAccessRepository repository;

  SharedAccessBloc({
    required this.generateInvitationCode,
    required this.repository,
  }) : super(const SharedAccessInitial()) {
    on<GenerateCodeRequested>(_onGenerateCode);
    on<LoadActiveInvitationCode>(_onLoadActiveCode);
    on<SubmitInvitationCode>(_onSubmitCode);
    on<LoadTrustedUsers>(_onLoadTrustedUsers);
    on<RemoveTrustedUserRequested>(_onRemoveTrustedUser);
    on<LoadTrustedUserAlerts>(_onLoadTrustedUserAlerts);
  }

  // =========================
  // LOAD ACTIVE CODE
  // =========================
  Future<void> _onLoadActiveCode(
    LoadActiveInvitationCode event,
    Emitter<SharedAccessState> emit,
  ) async {
    try {
      final result = await repository.getActiveInvitationCode(
        event.elderlyUserId,
      );

      if (result == null) {
        emit(const SharedAccessInitial());
        return;
      }

      emit(
        InvitationCodeGenerated(
          code: result["code"] as String,
          expiresAt: result["expiresAt"] as DateTime,
        ),
      );
    } catch (_) {
      emit(const SharedAccessInitial());
    }
  }

  // =========================
  // GENERATE CODE
  // =========================
  Future<void> _onGenerateCode(
    GenerateCodeRequested event,
    Emitter<SharedAccessState> emit,
  ) async {
    emit(const SharedAccessLoading());

    try {
      final result = await generateInvitationCode(
        elderlyUserId: event.elderlyUserId,
      );

      emit(
        InvitationCodeGenerated(
          code: result["code"] as String,
          expiresAt: result["expiresAt"] as DateTime,
        ),
      );
    } catch (_) {
      emit(const SharedAccessError("Failed to generate invitation code"));
    }
  }

  // =========================
  // SUBMIT CODE
  // =========================
  Future<void> _onSubmitCode(
    SubmitInvitationCode event,
    Emitter<SharedAccessState> emit,
  ) async {
    emit(const SharedAccessLoading());

    try {
      final elderlyUserId = await repository.validateAndConsumeInvitationCode(
        event.code,
      );

      await repository.linkTrustedUser(
        elderlyUserId: elderlyUserId,
        trustedUserId: event.trustedUserId,
      );

      final userData = await repository.getUserData(elderlyUserId);

      emit(
        SharedAccessLinked(
          elderlyUserId: elderlyUserId,
          elderlyUserName: userData["name"] ?? "Unknown",
          age: userData["age"],
          relationship: "Family",
        ),
      );
    } catch (e) {
      emit(const SharedAccessError("Invalid or expired invitation code"));
    }
  }

  // =========================
  // LOAD TRUSTED USERS ✅ (SOS SAFE)
  // =========================
  Future<void> _onLoadTrustedUsers(
    LoadTrustedUsers event,
    Emitter<SharedAccessState> emit,
  ) async {
    emit(const SharedAccessLoading());

    try {
      final ids = await repository.getTrustedUsers(event.elderlyUserId);

      final views = <TrustedUserView>[];
      for (final id in ids) {
        final data = await repository.getUserData(id);
        views.add(
          TrustedUserView(
            userId: id,
            name: data["name"] ?? "Unknown",
            phone: data["phone"] ?? "-",
          ),
        );
      }

      // ✅ SINGLE SOURCE OF TRUTH
      emit(TrustedUsersLoaded(views, hasTrustedUsers: views.isNotEmpty));
    } catch (_) {
      emit(const SharedAccessError("Failed to load trusted users"));
    }
  }

  // =========================
  // REMOVE TRUSTED USER
  // =========================
  Future<void> _onRemoveTrustedUser(
    RemoveTrustedUserRequested event,
    Emitter<SharedAccessState> emit,
  ) async {
    emit(const SharedAccessLoading());

    try {
      await repository.removeTrustedUser(
        elderlyUserId: event.elderlyUserId,
        trustedUserId: event.trustedUserId,
      );

      emit(TrustedUserRemoved(event.userName));

      // 🔄 Reload to update SOS visibility
      add(LoadTrustedUsers(elderlyUserId: event.elderlyUserId));
    } catch (_) {
      emit(const SharedAccessError("Failed to remove trusted user"));
    }
  }

  // =========================
  // LOAD ALERTS (FIXED)
  // =========================
  Future<void> _onLoadTrustedUserAlerts(
    LoadTrustedUserAlerts event,
    Emitter<SharedAccessState> emit,
  ) async {
    emit(const TrustedUserAlertsLoading());

    try {
      final alerts = await repository.getAlertsForTrustedUser(
        trustedUserId: event.trustedUserId, // ✅ FIX
      );

      emit(TrustedUserAlertsLoaded(alerts));
    } catch (_) {
      emit(const TrustedUserAlertsError("Failed to load alerts"));
    }
  }
}
