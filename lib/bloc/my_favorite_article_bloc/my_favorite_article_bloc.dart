import 'dart:io';

import 'package:think/bloc/my_favorite_article_bloc/my_favorite_article_event.dart';
import 'package:think/bloc/my_favorite_article_bloc/my_favorite_article_state.dart';
import 'package:think/model/all_article_model.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyFavoriteArticlesBloc
    extends Bloc<MyFavoriteArticlesEvent, MyFavoriteArticlesState> {
  AllArticlesRepo repo;
  int offset = 0;
  int limit = 10;
  MyFavoriteArticlesBloc({required this.repo})
      : super(MyFavoriteArticlesInitialState()) {
    on<FetchMyFavoriteArticlesEvent>(_onFetchMyFavoriteArticlesEvent);
    on<FetchNextMyFavoriteArticlesEvent>(_onFetchNextMyFavoriteArticlesEvent);
  }

  _onFetchMyFavoriteArticlesEvent(FetchMyFavoriteArticlesEvent event,
      Emitter<MyFavoriteArticlesState> emit) async {
    try {
      offset = 0;
      emit(MyFavoriteArticlesLoadingState());

      List<AllArticlesModel> aData;

      if (event.username != null) {
        // Fetch favorited articles by specific user
        aData = (await repo.getFavoritedArticlesByUser(event.username!, offset, limit))
            .cast<AllArticlesModel>();
      } else {
        // Fetch current user's favorited articles
        aData = (await repo.getMyFavoriteArticles(offset, limit))
            .cast<AllArticlesModel>();
      }

      if (aData.isEmpty) {
        emit(NoMyFavoriteArticlesState());
      } else {
        emit(MyFavoriteArticlesLoadedStete(myFavoriteArticleslist: aData));
        offset = offset + 10;
      }
    } on SocketException {
      emit(MyFavoriteArticlesNoInternetState());
    } catch (e) {
      print(e);
      emit(MyFavoriteArticlesErrorState(msg: e.toString()));
    }
  }

  _onFetchNextMyFavoriteArticlesEvent(FetchNextMyFavoriteArticlesEvent event,
      Emitter<MyFavoriteArticlesState> emit) async {
    MyFavoriteArticlesLoadedStete currentState =
        state as MyFavoriteArticlesLoadedStete;
    emit(MyFavoriteArticlesLoadedStete(
        myFavoriteArticleslist: currentState.myFavoriteArticleslist,
        hasReachedMax: false));
    if (currentState is MyFavoriteArticlesLoadedStete) {
      try {
        List<AllArticlesModel> aData =
            (await repo.getMyFavoriteArticles(offset, limit))
                .cast<AllArticlesModel>();
        if (aData.isEmpty) {
          emit(MyFavoriteArticlesLoadedStete(
              myFavoriteArticleslist: currentState.myFavoriteArticleslist,
              hasReachedMax: true));
        } else {
          emit(MyFavoriteArticlesLoadedStete(
            myFavoriteArticleslist: currentState.myFavoriteArticleslist + aData,
          ));
          offset = offset + 10;
        }
      } catch (e) {}
    }
  }
}
