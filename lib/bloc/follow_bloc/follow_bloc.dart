import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:think/bloc/follow_bloc/follow_event.dart';
import 'package:think/bloc/follow_bloc/follow_state.dart';
import 'package:think/repository/all_article_repo.dart';

class FollowBloc extends Bloc<FollowEvent, FollowState> {
  AllArticlesRepo repo;
  FollowBloc({required this.repo}) : super(FollowInitialState()) {
    on<FollowUserEvent>(_onFollowUser);
    on<UnFollowUserEvent>(_onUnFollowUser);
  }

  Future<void> _onFollowUser(FollowUserEvent event, Emitter<FollowState> emit) async {
    try {
      emit(FollowLoadingState());
      dynamic data = await repo.followUser(event.username!);
      if (data == true) {
        emit(FollowSuccessState());
      } else {
        emit(FollowErrorState(
            msg: "Something went wrong please try again later"));
      }
    } on SocketException {
      emit(FollowNoInternetState());
    } catch (e) {
      emit(FollowErrorState(msg: e.toString()));
    }
  }

  Future<void> _onUnFollowUser(UnFollowUserEvent event, Emitter<FollowState> emit) async {
    try {
      emit(FollowLoadingState());
      dynamic data = await repo.unFollowUser(event.username!);
      if (data == true) {
        emit(UnFollowSuccessState());
      } else {
        emit(FollowErrorState(
            msg: "Something went wrong please try again later"));
      }
    } on SocketException {
      emit(FollowNoInternetState());
    } catch (e) {
      emit(FollowErrorState(msg: e.toString()));
    }
  }
}
