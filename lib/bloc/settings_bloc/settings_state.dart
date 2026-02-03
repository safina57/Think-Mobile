import 'package:equatable/equatable.dart';

abstract class SettingsState extends Equatable {
  final String? imageUrl;
  final String? username;
  final String? bio;
  final String? email;

  const SettingsState({
    this.imageUrl,
    this.username,
    this.bio,
    this.email,
  });

  @override
  List<Object?> get props => [imageUrl, username, bio, email];
}

class SettingsInitialState extends SettingsState {
  const SettingsInitialState() : super();
}

class SettingsLoadingState extends SettingsState {
  const SettingsLoadingState({
    super.imageUrl,
    super.username,
    super.bio,
    super.email,
  });
}

class SettingsLoadedState extends SettingsState {
  const SettingsLoadedState({
    super.imageUrl,
    super.username,
    super.bio,
    super.email,
  });

  SettingsLoadedState copyWith({
    String? imageUrl,
    String? username,
    String? bio,
    String? email,
  }) {
    return SettingsLoadedState(
      imageUrl: imageUrl ?? this.imageUrl,
      username: username ?? this.username,
      bio: bio ?? this.bio,
      email: email ?? this.email,
    );
  }
}

class SettingsUpdatingState extends SettingsState {
  const SettingsUpdatingState({
    super.imageUrl,
    super.username,
    super.bio,
    super.email,
  });
}

class SettingsUpdateSuccessState extends SettingsState {
  final String message;

  const SettingsUpdateSuccessState({
    required this.message,
    super.imageUrl,
    super.username,
    super.bio,
    super.email,
  });

  @override
  List<Object?> get props => [message, ...super.props];
}

class SettingsPasswordChangedState extends SettingsState {
  const SettingsPasswordChangedState({
    super.imageUrl,
    super.username,
    super.bio,
    super.email,
  });
}

class SettingsErrorState extends SettingsState {
  final String message;

  const SettingsErrorState({
    required this.message,
    super.imageUrl,
    super.username,
    super.bio,
    super.email,
  });

  @override
  List<Object?> get props => [message, ...super.props];
}

class SettingsNoInternetState extends SettingsState {
  const SettingsNoInternetState({
    super.imageUrl,
    super.username,
    super.bio,
    super.email,
  });
}

class SettingsLoggedOutState extends SettingsState {
  const SettingsLoggedOutState() : super();
}
