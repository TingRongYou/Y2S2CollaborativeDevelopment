import '../../domain/entities/user.dart';

/// Base class for all user states
abstract class UserState {}

/// Nothing loaded yet
class UserInitial extends UserState {}

/// Loading state
class UserLoading extends UserState {}

/// When a user is loaded (single User model)
class UserLoaded extends UserState {
  final User user;

  UserLoaded(this.user);
}

/// On successful profile update
class UserSaveSuccess extends UserState {
  final User user;

  UserSaveSuccess(this.user);
}

/// Optional logout-clean state
class UserCleared extends UserState {}

/// Error state
class UserError extends UserState {
  final String message;

  UserError(this.message);
}
