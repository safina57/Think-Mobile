import 'dart:io';

import 'package:think/bloc/my_articles_bloc/my_articles_event.dart';
import 'package:think/bloc/my_articles_bloc/my_articles_state.dart';
import 'package:think/model/all_article_model.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyArticlesBloc extends Bloc<MyArticlesEvent, MyArticlesState> {
  AllArticlesRepo repo;
  int offset = 0;
  int limit = 10;
  MyArticlesBloc({required this.repo}) : super(MyArticlesInitialState()) {
    on<FetchMyArticlesEvent>(_onFetchMyArticlesEvent);
    on<FetchNextMyArticlesEvent>(_onFetchNextMyArticlesEvent);
    on<DeleteMyArticlesEvent>(_onDeleteMyArticleEvent);
  }

  void _onFetchMyArticlesEvent(
      FetchMyArticlesEvent event, Emitter<MyArticlesState> emit) async {
    try {
      offset = 0;
      emit(MyArticlesLoadingState());
      List<AllArticlesModel> myArticleslist;

      if (event.username != null) {
        // Fetch articles by specific author
        myArticleslist = (await repo.getArticlesByAuthor(event.username!, offset, limit))
            .cast<AllArticlesModel>();
      } else {
        // Fetch current user's articles
        myArticleslist = (await repo.getMyArticles(offset, limit))
            .cast<AllArticlesModel>();
      }

      if (myArticleslist.isEmpty) {
        emit(NoMyArticlesState());
      } else {
        emit(MyArticlesLoadedState(myArticleslist: myArticleslist));
        offset = offset + 10;
      }
    } on SocketException {
      emit(MyArticlesNoInternateState());
    } catch (e) {
      print(e);
      emit(MyArticlesErrorState(msg: e.toString()));
    }
  }

  _onFetchNextMyArticlesEvent(
      MyArticlesEvent event, Emitter<MyArticlesState> emit) async {
    MyArticlesLoadedState curentstate = state as MyArticlesLoadedState;
    emit(MyArticlesLoadedState(
        myArticleslist: curentstate.myArticleslist, hasReachedMax: false));
    if (curentstate is MyArticlesLoadedState) {
      try {
        List<AllArticlesModel> myArticleslist =
            (await repo.getMyArticles(offset, limit)).cast<AllArticlesModel>();
        if (myArticleslist.isEmpty) {
          emit(
            MyArticlesLoadedState(
                myArticleslist: curentstate.myArticleslist,
                hasReachedMax: true),
          );
        } else {
          emit(MyArticlesLoadedState(
              myArticleslist: curentstate.myArticleslist + myArticleslist));
          offset = offset + 10;
        }
      } on SocketException {
        emit(MyArticlesNoInternateState());
      } catch (e) {
        emit(MyArticlesLoadedState(
            myArticleslist: curentstate.myArticleslist, hasReachedMax: true));
      }
    }
  }

  _onDeleteMyArticleEvent(
      DeleteMyArticlesEvent event, Emitter<MyArticlesState> emit) async {
    try {
      emit(DeleteMyArticleLoadingState());
      dynamic data = await repo.deleteArticle(event.slug);
      if (data == 1) {
        emit(DeleteMyArticleSuccessState());
      } else {
        emit(DeleteMyArticleErrorState(
            msg: "Something want wrong please try again later"));
      }
    } on SocketException {
      emit(MyArticlesNoInternateState());
    } catch (e) {
      emit(
        DeleteMyArticleErrorState(
          msg: e.toString(),
        ),
      );
    }
  }
}
