import 'package:equatable/equatable.dart';

abstract class ArticleEditorState extends Equatable {
  final String title;
  final String description;
  final String body;
  final List<String> tagList;
  final bool isEditMode;
  final String? slug;

  const ArticleEditorState({
    this.title = '',
    this.description = '',
    this.body = '',
    this.tagList = const [],
    this.isEditMode = false,
    this.slug,
  });

  @override
  List<Object?> get props => [title, description, body, tagList, isEditMode, slug];
}

class ArticleEditorInitialState extends ArticleEditorState {
  const ArticleEditorInitialState() : super();
}

class ArticleEditorLoadingState extends ArticleEditorState {
  const ArticleEditorLoadingState({
    super.title,
    super.description,
    super.body,
    super.tagList,
    super.isEditMode,
    super.slug,
  });
}

class ArticleEditorLoadedState extends ArticleEditorState {
  const ArticleEditorLoadedState({
    required super.title,
    required super.description,
    required super.body,
    required super.tagList,
    super.isEditMode = false,
    super.slug,
  });

  ArticleEditorLoadedState copyWith({
    String? title,
    String? description,
    String? body,
    List<String>? tagList,
    bool? isEditMode,
    String? slug,
  }) {
    return ArticleEditorLoadedState(
      title: title ?? this.title,
      description: description ?? this.description,
      body: body ?? this.body,
      tagList: tagList ?? this.tagList,
      isEditMode: isEditMode ?? this.isEditMode,
      slug: slug ?? this.slug,
    );
  }
}

class ArticleEditorSubmittingState extends ArticleEditorState {
  const ArticleEditorSubmittingState({
    required super.title,
    required super.description,
    required super.body,
    required super.tagList,
    super.isEditMode,
    super.slug,
  });
}

class ArticleEditorSuccessState extends ArticleEditorState {
  final String message;
  final String? newSlug;

  const ArticleEditorSuccessState({
    required this.message,
    this.newSlug,
    super.title,
    super.description,
    super.body,
    super.tagList,
    super.isEditMode,
    super.slug,
  });

  @override
  List<Object?> get props => [message, newSlug, ...super.props];
}

class ArticleEditorErrorState extends ArticleEditorState {
  final String message;

  const ArticleEditorErrorState({
    required this.message,
    super.title,
    super.description,
    super.body,
    super.tagList,
    super.isEditMode,
    super.slug,
  });

  @override
  List<Object?> get props => [message, ...super.props];
}

class ArticleEditorNoInternetState extends ArticleEditorState {
  const ArticleEditorNoInternetState({
    super.title,
    super.description,
    super.body,
    super.tagList,
    super.isEditMode,
    super.slug,
  });
}
