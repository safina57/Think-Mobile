import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:think/bloc/all_articles_bloc/all_articles_event.dart';
import 'package:think/bloc/all_articles_bloc/all_articles_state.dart';
import 'package:think/model/all_article_model.dart';
import 'package:think/repository/all_article_repo.dart';

class AllArticlesBloc extends Bloc<AllArticlesEvent, AllArticlesState> {
  AllArticlesRepo repo;
  int offset = 0;
  final int limit = 10;
  AllArticlesBloc({required this.repo}) : super(AllArticlesInitialState()) {
    on<FetchAllArticlesEvent>(onFetchAllArticlesEvent);
    on<FetchNextAllArticlesEvent>(onFetchNextAllArticlesEvent);
  }

  Future<void> onFetchAllArticlesEvent(
    FetchAllArticlesEvent event,
    Emitter<AllArticlesState> emit,
  ) async {
    try {
      offset = 0;
      emit(AllArticlesLoadingState());
      List<AllArticlesModel> aData = (await repo.getAllArticlesData(
        offset: offset,
        limit: limit,
      )).cast<AllArticlesModel>();
      if (aData.isEmpty) {
        emit(NoAllArticlesState());
      } else {
        emit(AllArticlesLoadedState(allArticleslist: aData));
        offset = offset + 10;
      }
    } on SocketException {
      emit(AllArticlesNoInternetState());
    } catch (e) {
      emit(AllArticlesErrorState(msg: e.toString()));
    }
  }

  Future<void> onFetchNextAllArticlesEvent(
    FetchNextAllArticlesEvent event,
    Emitter<AllArticlesState> emit,
  ) async {
    AllArticlesLoadedState curentstate = state as AllArticlesLoadedState;
    emit(
      AllArticlesLoadedState(
        allArticleslist: curentstate.allArticleslist,
        hasReachedMax: false,
      ),
    );
    try {
      List<AllArticlesModel> myArticleslist = (await repo.getAllArticlesData(
        offset: offset,
        limit: limit,
      )).cast<AllArticlesModel>();
      if (myArticleslist.isEmpty) {
        emit(
          AllArticlesLoadedState(
            allArticleslist: curentstate.allArticleslist,
            hasReachedMax: true,
          ),
        );
      } else {
        emit(
          AllArticlesLoadedState(
            allArticleslist: curentstate.allArticleslist + myArticleslist,
          ),
        );
        offset = offset + 10;
      }
    } on SocketException {
      emit(AllArticlesNoInternetState());
    } catch (e) {
      emit(
        AllArticlesLoadedState(
          allArticleslist: curentstate.allArticleslist,
          hasReachedMax: true,
        ),
      );
    }
  }
}
