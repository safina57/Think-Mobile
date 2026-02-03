import 'dart:io';

import 'package:think/bloc/add_comment_bloc/add_comment_event.dart';
import 'package:think/bloc/add_comment_bloc/add_comment_state.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddCommentBloc extends Bloc<AddCommentEvent, AddCommentState> {
  AllArticlesRepo repo = AllArticlesImpl();
  AddCommentBloc({required this.repo}) : super(AddCommentInitialState()) {
    on<SubmitCommentEvent>(_onSubmitCommentEvent);
  }
  Future<void> _onSubmitCommentEvent(
      SubmitCommentEvent event, Emitter<AddCommentState> emit) async {
    try {
      print('[AddCommentBloc] Submitting comment for slug: ${event.slug}');
      emit(AddCommentLoadingState());
      dynamic data = await repo.addComment(event.addCommentModel, event.slug!);
      print('[AddCommentBloc] Add comment result: $data');
      // The repository returns a success message string on success, throws on error
      if (data is String && data.isNotEmpty) {
        print('[AddCommentBloc] Emitting AddCommentSuccessState');
        emit(AddCommentSuccessState());
      } else {
        emit(AddCommentErroeState(msg: data.toString()));
      }
    } on SocketException {
      print('[AddCommentBloc] No internet');
      emit(AddCommentNoInternetState());
    } catch (e) {
      print('[AddCommentBloc] Error: $e');
      emit(AddCommentErroeState(msg: e.toString()));
    }
  }
}