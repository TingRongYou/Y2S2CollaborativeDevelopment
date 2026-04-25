import 'package:equatable/equatable.dart';

import '../../domain/entities/user.dart';

abstract class UserEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

// ------------------------------------------------------
// LOAD USER BY ID
// ------------------------------------------------------
class LoadUserProfile extends UserEvent {
  final String userId;

  LoadUserProfile(this.userId);

  @override
  List<Object?> get props => [userId];
}

// ------------------------------------------------------
// LOAD CURRENT LOGGED-IN USER
// ------------------------------------------------------
class LoadCurrentUser extends UserEvent {}

// ------------------------------------------------------
// SAVE / UPDATE USER PROFILE
// ------------------------------------------------------
class SaveUserProfile extends UserEvent {
  final User updatedUser;

  SaveUserProfile(this.updatedUser);

  @override
  List<Object?> get props => [updatedUser];
}

// ------------------------------------------------------
// CLEAR USER (LOGOUT)
// ------------------------------------------------------
class UserClearRequested extends UserEvent {}
