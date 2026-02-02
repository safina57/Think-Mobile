import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:think/bloc/article_editor_bloc/article_editor_event.dart';
import 'package:think/bloc/article_editor_bloc/article_editor_state.dart';
import 'package:think/model/new_article_model.dart';
import 'package:think/repository/all_article_repo.dart';

class ArticleEditorBloc extends Bloc<ArticleEditorEvent, ArticleEditorState> {
  final AllArticlesRepo repo;

  ArticleEditorBloc({required this.repo}) : super(const ArticleEditorInitialState()) {
    on<LoadArticleForEditEvent>(_onLoadArticleForEdit);
    on<ResetEditorEvent>(_onResetEditor);
    on<SubmitArticleEditorEvent>(_onSubmitArticle);
  }

  Future<void> _onLoadArticleForEdit(
    LoadArticleForEditEvent event,
    Emitter<ArticleEditorState> emit,
  ) async {
    try {
      emit(const ArticleEditorLoadingState());

      final articles = await repo.getArticle(event.slug);
      if (articles.isNotEmpty && articles.first.article != null) {
        final article = articles.first.article!;
        emit(ArticleEditorLoadedState(
          title: article.title ?? '',
          description: article.description ?? '',
          body: article.body ?? '',
          tagList: article.tagList ?? [],
          isEditMode: true,
          slug: article.slug,
        ));
      } else {
        emit(const ArticleEditorErrorState(message: 'Article not found'));
      }
    } on SocketException {
      emit(const ArticleEditorNoInternetState());
    } catch (e) {
      emit(ArticleEditorErrorState(message: e.toString()));
    }
  }

  void _onResetEditor(
    ResetEditorEvent event,
    Emitter<ArticleEditorState> emit,
  ) {
    emit(const ArticleEditorLoadedState(
      title: '',
      description: '',
      body: '',
      tagList: [],
      isEditMode: false,
    ));
  }

  Future<void> _onSubmitArticle(
    SubmitArticleEditorEvent event,
    Emitter<ArticleEditorState> emit,
  ) async {
    try {
      emit(ArticleEditorSubmittingState(
        title: event.title,
        description: event.description,
        body: event.body,
        tagList: event.tagList,
        isEditMode: event.slug != null,
        slug: event.slug,
      ));

      final articleModel = ArticleModel(
        article: Article(
          title: event.title,
          description: event.description,
          body: event.body,
          tagList: event.tagList,
        ),
      );

      if (event.slug != null) {
        // Update existing article
        await repo.updateArticle(articleModel, event.slug!);
        emit(ArticleEditorSuccessState(
          message: 'Article updated successfully',
          newSlug: event.slug,
          title: event.title,
          description: event.description,
          body: event.body,
          tagList: event.tagList,
          isEditMode: true,
          slug: event.slug,
        ));
      } else {
        // Create new article
        final result = await repo.addNewArticle(articleModel);
        // Result should be the slug of the created article
        final slug = result is String ? result : null;
        emit(ArticleEditorSuccessState(
          message: 'Article created successfully',
          newSlug: slug,
          title: event.title,
          description: event.description,
          body: event.body,
          tagList: event.tagList,
          isEditMode: false,
        ));
      }
    } on SocketException {
      emit(ArticleEditorNoInternetState(
        title: event.title,
        description: event.description,
        body: event.body,
        tagList: event.tagList,
        isEditMode: event.slug != null,
        slug: event.slug,
      ));
    } catch (e) {
      emit(ArticleEditorErrorState(
        message: e.toString(),
        title: event.title,
        description: event.description,
        body: event.body,
        tagList: event.tagList,
        isEditMode: event.slug != null,
        slug: event.slug,
      ));
    }
  }
}
