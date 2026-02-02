import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {}

class UpdateProfileEvent extends SettingsEvent {
  final String? imageUrl;
  final String? username;
  final String? bio;
  final String? email;

  UpdateProfileEvent({
    this.imageUrl,
    this.username,
    this.bio,
    this.email,
  });

  @override
  List<Object?> get props => [imageUrl, username, bio, email];
}

class ChangePasswordEvent extends SettingsEvent {
  final String newPassword;

  ChangePasswordEvent({required this.newPassword});

  @override
  List<Object?> get props => [newPassword];
}

class LogoutEvent extends SettingsEvent {}
