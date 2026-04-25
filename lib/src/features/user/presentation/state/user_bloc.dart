import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/user_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../application/usecases/get_user_profile.dart';
import '../../application/usecases/update_user.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUserProfile _getUserProfile;
  final UpdateUser _updateUser;
  final UserRepository _userRepository;
  final AuthRepository _authRepository;

  UserBloc({
    required UserRepository userRepository,
    required AuthRepository authRepository,
  }) : _getUserProfile = GetUserProfile(userRepository),
       _updateUser = UpdateUser(userRepository),
       _userRepository = userRepository,
       _authRepository = authRepository,
       super(UserInitial()) {
    // Loaders
    on<LoadUserProfile>(_onLoadUserProfile);
    on<LoadCurrentUser>(_onLoadCurrentUser);

    // Save user
    on<SaveUserProfile>(_onSaveUserProfile);

    // Logout / clear
    on<UserClearRequested>(_onUserClear);
  }

  // ------------------------------------------------------
  // LOAD USER BY ID
  // ------------------------------------------------------
  Future<void> _onLoadUserProfile(
    LoadUserProfile event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final user = await _getUserProfile(event.userId);
      emit(UserLoaded(user));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  // ------------------------------------------------------
  // LOAD CURRENT USER
  // ------------------------------------------------------
  Future<void> _onLoadCurrentUser(
    LoadCurrentUser event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      final user = await _userRepository.getCurrentUser();
      if (user == null) {
        emit(UserError("No user logged in"));
        return;
      }

      emit(UserLoaded(user));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  // ------------------------------------------------------
  // SAVE USER PROFILE
  // ------------------------------------------------------
  Future<void> _onSaveUserProfile(
    SaveUserProfile event,
    Emitter<UserState> emit,
  ) async {
    emit(UserLoading());
    try {
      await _updateUser(event.updatedUser);
      emit(UserSaveSuccess(event.updatedUser));
    } catch (e) {
      emit(UserError("Failed to update user: $e"));
    }
  }

  // ------------------------------------------------------
  // CLEAR USER (LOGOUT)
  // ------------------------------------------------------
  Future<void> _onUserClear(
    UserClearRequested event,
    Emitter<UserState> emit,
  ) async {
    await _authRepository.signOut();
    emit(UserInitial());
  }
}
