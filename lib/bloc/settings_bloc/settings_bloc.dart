import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:think/bloc/settings_bloc/settings_event.dart';
import 'package:think/bloc/settings_bloc/settings_state.dart';
import 'package:think/config/hive_store.dart';
import 'package:think/model/profile_model.dart';
import 'package:think/model/user_model.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:hive_flutter/adapters.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final AllArticlesRepo repo;

  SettingsBloc({required this.repo}) : super(const SettingsInitialState()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<ChangePasswordEvent>(_onChangePassword);
    on<LogoutEvent>(_onLogout);
  }

  Future<void> _onLoadSettings(
    LoadSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(const SettingsLoadingState());

      // Try to load from Hive first
      Box<UserAccessData>? userBox = await hiveStore.isExistUserAccessData();
      if (userBox != null && userBox.values.isNotEmpty) {
        final userData = userBox.values.first;
        emit(SettingsLoadedState(
          imageUrl: userData.image,
          username: userData.userName,
          bio: userData.bio,
          email: userData.email,
        ));
        return;
      }

      // Fallback to API
      final profileList = await repo.getProfileData();
      if (profileList.isNotEmpty && profileList.first.user != null) {
        final user = profileList.first.user!;
        emit(SettingsLoadedState(
          imageUrl: user.image,
          username: user.username,
          bio: user.bio,
          email: user.email,
        ));
      } else {
        emit(const SettingsErrorState(message: 'Failed to load profile'));
      }
    } on SocketException {
      emit(const SettingsNoInternetState());
    } catch (e) {
      emit(SettingsErrorState(message: e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(SettingsUpdatingState(
        imageUrl: event.imageUrl,
        username: event.username,
        bio: event.bio,
        email: event.email,
      ));

      final profileModel = ProfileModel(
        user: User(
          image: event.imageUrl,
          username: event.username,
          bio: event.bio,
          email: event.email,
        ),
      );

      await repo.updateProfile(profileModel);

      emit(SettingsUpdateSuccessState(
        message: 'Profile updated successfully',
        imageUrl: event.imageUrl,
        username: event.username,
        bio: event.bio,
        email: event.email,
      ));
    } on SocketException {
      emit(SettingsNoInternetState(
        imageUrl: event.imageUrl,
        username: event.username,
        bio: event.bio,
        email: event.email,
      ));
    } catch (e) {
      emit(SettingsErrorState(
        message: e.toString(),
        imageUrl: event.imageUrl,
        username: event.username,
        bio: event.bio,
        email: event.email,
      ));
    }
  }

  Future<void> _onChangePassword(
    ChangePasswordEvent event,
    Emitter<SettingsState> emit,
  ) async {
    final currentState = state;
    try {
      emit(SettingsUpdatingState(
        imageUrl: currentState.imageUrl,
        username: currentState.username,
        bio: currentState.bio,
        email: currentState.email,
      ));

      final profileModel = ProfileModel(
        user: User(
          password: event.newPassword,
        ),
      );

      await repo.changePassword(profileModel);

      emit(SettingsPasswordChangedState(
        imageUrl: currentState.imageUrl,
        username: currentState.username,
        bio: currentState.bio,
        email: currentState.email,
      ));
    } on SocketException {
      emit(SettingsNoInternetState(
        imageUrl: currentState.imageUrl,
        username: currentState.username,
        bio: currentState.bio,
        email: currentState.email,
      ));
    } catch (e) {
      emit(SettingsErrorState(
        message: e.toString(),
        imageUrl: currentState.imageUrl,
        username: currentState.username,
        bio: currentState.bio,
        email: currentState.email,
      ));
    }
  }

  Future<void> _onLogout(
    LogoutEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await hiveStore.logOut();
      emit(const SettingsLoggedOutState());
    } catch (e) {
      emit(SettingsErrorState(message: e.toString()));
    }
  }
}
