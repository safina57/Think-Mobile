import 'dart:io';

import 'package:think/bloc/like_article_bloc/like_article_event.dart';
import 'package:think/bloc/like_article_bloc/like_article_state.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LikeBloc extends Bloc<LikeEvent, LikeState> {
  AllArticlesRepo repo;
  LikeBloc({required this.repo}) : super(LikeInitialState()) {
    on<LikeArticleEvent>(_onLikeArticle);
    on<RemoveLikeArticleEvent>(_onRemoveLikeArticle);
  }
  Future<void> _onLikeArticle(
    LikeArticleEvent event,
    Emitter<LikeState> emit,
  ) async {
    try {
      print('[LikeBloc] Liking article: ${event.slug}');
      emit(LikeLoadingState());
      dynamic data = await repo.likeArticle(event.slug);
      print('[LikeBloc] Like result: $data');
      if (data == true) {
        print('[LikeBloc] Emitting LikeSuccessState');
        emit(
          LikeSuccessState(msg: "Item added successfully in favourite list"),
        );
      }
    } on SocketException {
      print('[LikeBloc] No internet');
      emit(LikeNoInternetState());
    } catch (e) {
      print('[LikeBloc] Error: $e');
      emit(LikeErrorState(msg: e.toString()));
    }
  }

  Future<void> _onRemoveLikeArticle(
    RemoveLikeArticleEvent event,
    Emitter<LikeState> emit,
  ) async {
    try {
      print('[LikeBloc] Unliking article: ${event.slug}');
      emit(LikeLoadingState());
      dynamic data = await repo.removeLikeArticle(event.slug);
      print('[LikeBloc] Unlike result: $data');
      if (data == true) {
        print('[LikeBloc] Emitting RemoveLikeSuccessState');
        emit(
          RemoveLikeSuccessState(
            msg: "Item removed successfully in favourite list",
          ),
        );
      }
    } on SocketException {
      print('[LikeBloc] No internet');
      emit(LikeNoInternetState());
    } catch (e) {
      print('[LikeBloc] Error: $e');
      emit(LikeErrorState(msg: e.toString()));
    }
  }
}
