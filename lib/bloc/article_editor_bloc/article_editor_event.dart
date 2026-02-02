import 'package:equatable/equatable.dart';

abstract class ArticleEditorEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadArticleForEditEvent extends ArticleEditorEvent {
  final String slug;
  LoadArticleForEditEvent({required this.slug});

  @override
  List<Object?> get props => [slug];
}

class ResetEditorEvent extends ArticleEditorEvent {}

class UpdateTitleEvent extends ArticleEditorEvent {
  final String title;
  UpdateTitleEvent({required this.title});

  @override
  List<Object?> get props => [title];
}

class UpdateDescriptionEvent extends ArticleEditorEvent {
  final String description;
  UpdateDescriptionEvent({required this.description});

  @override
  List<Object?> get props => [description];
}

class UpdateBodyEvent extends ArticleEditorEvent {
  final String body;
  UpdateBodyEvent({required this.body});

  @override
  List<Object?> get props => [body];
}

class AddTagEvent extends ArticleEditorEvent {
  final String tag;
  AddTagEvent({required this.tag});

  @override
  List<Object?> get props => [tag];
}

class RemoveTagEvent extends ArticleEditorEvent {
  final String tag;
  RemoveTagEvent({required this.tag});

  @override
  List<Object?> get props => [tag];
}

class SubmitArticleEditorEvent extends ArticleEditorEvent {
  final String title;
  final String description;
  final String body;
  final List<String> tagList;
  final String? slug; // null for new article, non-null for edit

  SubmitArticleEditorEvent({
    required this.title,
    required this.description,
    required this.body,
    required this.tagList,
    this.slug,
  });

  @override
  List<Object?> get props => [title, description, body, tagList, slug];
}
