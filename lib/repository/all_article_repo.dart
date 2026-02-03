import 'dart:convert';
import 'package:think/config/constant.dart';
import 'package:think/config/hive_store.dart';
import 'package:think/model/all_article_model.dart';
import 'package:think/model/comment_model.dart';
import 'package:think/model/new_article_model.dart';
import 'package:think/model/profile_model.dart';
import 'package:think/model/user_model.dart';
import 'package:think/services/user_client.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;

abstract class AllArticlesRepo {
  Future<List<AllArticlesModel>> getAllArticlesData({int offset, int limit});
  Future<List<AllArticlesModel>> getYourFeedData({int offset, int limit});
  Future<List<AllArticlesModel>> getMyArticles(int offset, int limit);
  Future<List<AllArticlesModel>> getArticlesByAuthor(String author, int offset, int limit);
  Future<List<AllArticlesModel>> getFavoritedArticlesByUser(String username, int offset, int limit);
  Future<bool> deleteArticle(String slug);
  Future<List<AllArticlesModel>> getMyFavoriteArticles(int offset, int limit);
  Future<dynamic> addNewArticle(ArticleModel newArticleModel);
  Future<dynamic> updateArticle(ArticleModel newArticleModel, String slug);
  Future<String> addComment(AddCommentModel addCommentModel, String slug);
  Future<List<ArticleModel>> getArticle(String slug);
  Future<List<CommentModel>> getComment(String slug);
  Future<int> deleteComment(String commentId, String slug);
  Future<List<ProfileModel>> getProfileData();
  Future<ProfileModel> getUserProfile(String username);
  Future<dynamic> updateProfile(ProfileModel profileModel);
  Future<dynamic> changePassword(ProfileModel profileModel);
  Future<dynamic> fetchAllTags();
  Future<dynamic> fetchSearchTags(String title);
  Future<dynamic> likeArticle(String slug);
  Future<dynamic> removeLikeArticle(String slug);
  Future<dynamic> followUser(String username);
  Future<dynamic> unFollowUser(String username);
}

class AllArticlesImpl extends AllArticlesRepo {
  @override
  Future<List<AllArticlesModel>> getAllArticlesData(
      {int? offset, int? limit}) async {
    String url = ApiConstant.ALL_ARTICLES + "?offset=$offset&limit=$limit";
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    // dynamic jsonData =jsonDecode(response.body);
    if (response.statusCode == 401) {
      dynamic data = response.body;
      return data;
    }
    if (response.statusCode == 200) {
      // dynamic data = jsonDecode(jsonData);
      List<dynamic> data = jsonData["articles"];
      List<AllArticlesModel> s =
          List.from((data).map((e) => AllArticlesModel.fromJson(e)));
      return s;
    } else {
      throw Exception();
    }
  }

  @override
  Future<List<AllArticlesModel>> getYourFeedData(
      {int? offset, int? limit}) async {
    String url = ApiConstant.YOUR_FEED + "?offset=$offset&limit=$limit";
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 401) {
      dynamic data = response.body;
      return data;
    }
    if (response.statusCode == 200) {
      List<dynamic> data = jsonData["articles"];
      List<AllArticlesModel> s =
          List.from((data).map((e) => AllArticlesModel.fromJson(e)));
      return s;
    } else {
      throw Exception();
    }
  }

  Future<List<AllArticlesModel>> getMyArticles(int offset, int limit) async {
    Box<UserAccessData>? detailModel = await hiveStore.isExistUserAccessData();
    String url = ApiConstant.MY_ARTICLES +
        "?author=${detailModel?.values.first.userName}" +
        "&offset=$offset&limit=$limit";
    // print(url);
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    // int totalCount = jsonData['articlesCount'];
    // print(totalCount);
    // Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      List<dynamic> data = jsonData["articles"];
      List<AllArticlesModel> s =
          List.from((data).map((e) => AllArticlesModel.fromJson(e)));
      return s;
    } else {
      throw Exception();
    }
  }

  Future<List<AllArticlesModel>> getMyFavoriteArticles(
      int offset, int limit) async {
    Box<UserAccessData>? detailModel = await hiveStore.isExistUserAccessData();
    String url = ApiConstant.MY_FAVORITE_ARTICLES +
        "?favorited=${detailModel?.values.first.userName}" +
        "&offset=$offset&limit=$limit";
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      List<dynamic> data = jsonData["articles"];
      List<AllArticlesModel> s =
          List.from((data).map((e) => AllArticlesModel.fromJson(e)));
      return s;
    } else {
      throw Exception();
    }
  }

  @override
  Future<List<AllArticlesModel>> getArticlesByAuthor(
      String author, int offset, int limit) async {
    try {
      String url = ApiConstant.ALL_ARTICLES +
          "?author=$author&offset=$offset&limit=$limit";
      print('[getArticlesByAuthor] URL: $url');
      http.Response response = await UserClient.instance.doGet(url);
      print('[getArticlesByAuthor] Status: ${response.statusCode}');
      print('[getArticlesByAuthor] Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        Map<String, dynamic> jsonData = json.decode(response.body);
        print('[getArticlesByAuthor] JSON keys: ${jsonData.keys}');
        List<dynamic> data = jsonData["articles"];
        print('[getArticlesByAuthor] Articles count: ${data.length}');
        List<AllArticlesModel> s =
            List.from((data).map((e) => AllArticlesModel.fromJson(e)));
        print('[getArticlesByAuthor] Successfully parsed ${s.length} articles');
        return s;
      } else {
        throw Exception('Failed to load articles: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('[getArticlesByAuthor] Error: $e');
      rethrow;
    }
  }

  @override
  Future<List<AllArticlesModel>> getFavoritedArticlesByUser(
      String username, int offset, int limit) async {
    try {
      String url = ApiConstant.ALL_ARTICLES +
          "?favorited=$username&offset=$offset&limit=$limit";
      print('[getFavoritedArticlesByUser] URL: $url');
      http.Response response = await UserClient.instance.doGet(url);
      print('[getFavoritedArticlesByUser] Status: ${response.statusCode}');
      print('[getFavoritedArticlesByUser] Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        Map<String, dynamic> jsonData = json.decode(response.body);
        print('[getFavoritedArticlesByUser] JSON keys: ${jsonData.keys}');
        List<dynamic> data = jsonData["articles"];
        print('[getFavoritedArticlesByUser] Articles count: ${data.length}');
        List<AllArticlesModel> s =
            List.from((data).map((e) => AllArticlesModel.fromJson(e)));
        print('[getFavoritedArticlesByUser] Successfully parsed ${s.length} articles');
        return s;
      } else {
        throw Exception('Failed to load favorited articles: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('[getFavoritedArticlesByUser] Error: $e');
      rethrow;
    }
  }

  @override
  Future<ProfileModel> getUserProfile(String username) async {
    String url = ApiConstant.BASE_URL + ApiConstant.SUB_URL + "/profiles/$username";
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      // Profile endpoint returns {"profile": {...}}
      Map<String, dynamic> profileData = jsonData["profile"];
      // Convert profile format to user format for ProfileModel
      ProfileModel profile = ProfileModel(
        user: User(
          username: profileData['username'],
          bio: profileData['bio'],
          image: profileData['image'],
          following: profileData['following'],
        ),
      );
      return profile;
    } else {
      throw Exception('Failed to load profile');
    }
  }

  Future addNewArticle(ArticleModel newArticleModel) async {
    String url = ApiConstant.ADD_ARTICLE;
    Map<String, dynamic> body = newArticleModel.toJson();
    http.Response response = await UserClient.instance.doPostArticle(url, body);
    // print(body);
    dynamic jsonData = jsonDecode(response.body);
    String message = '';
    if (jsonData['errors'] != null) {
      Map<String, dynamic> errors = jsonData['errors'];
      String fieldName = errors.keys.first;
      String errorValue = errors[fieldName][0];
      message = '$fieldName $errorValue';
    }
    // for error text shoe only
    // if (jsonData['errors'] != null) {
    //   Map<String, dynamic> errors = jsonData['errors'];
    //   String fieldName = errors.keys.first;
    //   errorMessage = errors[fieldName][0];
    //   // Remove unnecessary parts
    //   errorMessage = errorMessage
    //       .replaceAll('{"$fieldName":', '')
    //       .replaceAll('[', '')
    //       .replaceAll(']', '')
    //       .replaceAll('"', '');
    // }
    if (response.statusCode == 201) {
      // Return the created article's slug
      if (jsonData['article'] != null && jsonData['article']['slug'] != null) {
        return jsonData['article']['slug'] as String;
      }
      return response.reasonPhrase.toString();
    } else if (response.statusCode == 403) {
      throw message;
    } else {
      throw message;
    }
  }

  Future<List<ArticleModel>> getArticle(String slug) async {
    String url = ApiConstant.GET_ARTICLE + "/${slug}";
    // print(url);
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      ArticleModel articleModel = ArticleModel.fromJson(jsonData);
      return [articleModel];
      // dynamic data = jsonDecode(jsonData);
      // List<dynamic> data = jsonData["articles"];
      // List<ArticleModel> s =
      //     List.from((data).map((e) => ArticleModel.fromJson(e)));
      // return s;
    } else {
      throw Exception();
    }
  }

  Future updateArticle(ArticleModel newArticleModel, String slug) async {
    String url = ApiConstant.UPDATE_ARTICLE + "/${slug}";
    Map<String, dynamic> body = newArticleModel.toJson();
    http.Response response =
        await UserClient.instance.doUpdateArticle(url, body);
    // print(body);
    dynamic jsonData = jsonDecode(response.body);
    String message = '';
    if (jsonData['errors'] != null) {
      Map<String, dynamic> errors = jsonData['errors'];
      String fieldName = errors.keys.first;
      String errorValue = errors[fieldName][0];
      message = '$fieldName $errorValue';
    }
    if (response.statusCode == 200) {
      return message;
    } else if (response.statusCode == 403) {
      throw message;
    } else {
      throw message;
    }
  }

  Future<String> addComment(
      AddCommentModel addCommentModel, String slug) async {
    try {
      String url =
          ApiConstant.BASE_COMMENT_URL + "/${slug}" + ApiConstant.END_COMMENT_URL;
      print('[addComment] URL: $url');
      Map<String, dynamic> body = addCommentModel.toJson();
      http.Response response = await UserClient.instance.doPostComment(url, body);
      print('[addComment] Status: ${response.statusCode}');
      print('[addComment] Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return 'Comment posted successfully';
      } else {
        dynamic jsonData = jsonDecode(response.body);
        String message = '';
        if (jsonData['errors'] != null) {
          Map<String, dynamic> errors = jsonData['errors'];
          String fieldName = errors.keys.first;
          String errorValue = errors[fieldName][0];
          message = '$fieldName $errorValue';
        }
        throw message.isNotEmpty ? message : 'Failed to post comment: ${response.statusCode}';
      }
    } catch (e) {
      print('[addComment] Error: $e');
      rethrow;
    }
  }

  Future<List<CommentModel>> getComment(String slug) async {
    try {
      String url =
          ApiConstant.BASE_COMMENT_URL + "/${slug}" + ApiConstant.END_COMMENT_URL;
      print('[getComment] URL: $url');
      http.Response response = await UserClient.instance.doGet(url);
      print('[getComment] Status: ${response.statusCode}');
      print('[getComment] Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          Map<String, dynamic> jsonData = json.decode(response.body);
          print('[getComment] JSON keys: ${jsonData.keys}');

          // Handle case where comments might be empty array
          if (!jsonData.containsKey("comments")) {
            print('[getComment] No "comments" key in response');
            return [];
          }

          List<dynamic> data = jsonData["comments"];
          print('[getComment] Comments array length: ${data.length}');

          if (data.isEmpty) {
            print('[getComment] Comments array is empty, returning empty list');
            return [];
          }

          List<CommentModel> s = List<CommentModel>.from(
              data.map((e) => CommentModel.fromJson(e as Map<String, dynamic>)));
          print('[getComment] Successfully parsed ${s.length} comments');
          return s;
        } catch (parseError) {
          print('[getComment] Parsing error: $parseError');
          print('[getComment] Raw response: ${response.body}');
          throw Exception('Failed to parse comments: $parseError');
        }
      } else {
        print('[getComment] Non-2xx status code: ${response.statusCode}');
        throw Exception('Failed to load comments: ${response.statusCode} - ${response.body}');
      }
    } catch (e, stackTrace) {
      print('[getComment] Error: $e');
      print('[getComment] StackTrace: $stackTrace');
      rethrow;
    }
  }

  Future<bool> deleteArticle(String slug) async {
    String url = ApiConstant.BASE_COMMENT_URL + "/${slug}";
    http.Response response = await UserClient.instance.doDelete(url);
    // Map<String, dynamic> jsonData = json.decode(response.body);
    // dynamic jsonData =jsonDecode(response.body);
    if (response.statusCode == 204) {
      return true;
    } else if (response.statusCode == 200 || response.statusCode == 202) {
      return true;
    } else {
      throw Exception();
    }
  }

  Future<int> deleteComment(String commentId, String slug) async {
    try {
      String url = ApiConstant.BASE_COMMENT_URL +
          "/${slug}" +
          ApiConstant.END_COMMENT_URL +
          "/${commentId}";
      print('[deleteComment] URL: $url');
      http.Response response = await UserClient.instance.doDelete(url);
      print('[deleteComment] Status: ${response.statusCode}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return 1;
      } else {
        throw Exception('Failed to delete comment: ${response.statusCode}');
      }
    } catch (e) {
      print('[deleteComment] Error: $e');
      rethrow;
    }
  }

  @override
  Future<List<ProfileModel>> getProfileData() async {
    String url = ApiConstant.USER_PROFILE;
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      ProfileModel profile = ProfileModel.fromJson(jsonData);
      return [profile];
    } else {
      throw Exception();
    }
  }

  Future updateProfile(ProfileModel profileModel) async {
    String url = ApiConstant.UPDATE_USER;
    Map<String, dynamic> body = profileModel.toJson();
    http.Response response =
        await UserClient.instance.doUpdateProfile(url, body);
    // print("updateProfile main repo body ==> ${response.body}");
    dynamic jsonResponse = jsonDecode(response.body);
    dynamic jsonData=jsonResponse['user'];
    String message = '';
    if (jsonResponse['errors'] != null) {
      Map<String, dynamic> errors = jsonResponse['errors'];
      String fieldName = errors.keys.first;
      String errorValue = errors[fieldName][0];
      message = '$fieldName $errorValue';
    }
    if (response.statusCode == 200) {
      await hiveStore.updateSession(
        email: jsonData["email"],
        userName: jsonData["username"],
        bio: jsonData["bio"],
        image: jsonData["image"],
        token: jsonData["token"],
      );
      return response.body;
    } else if (response.statusCode == 403) {
      throw message;
    } else {
      throw message;
    }
  }

  Future changePassword(ProfileModel profileModel) async {
    String url = ApiConstant.UPDATE_USER;
    Map<String, dynamic> body = profileModel.toJson();
    http.Response response =
        await UserClient.instance.doChangePassword(url, body);
    // print("password main repo body ==> ${response.body}");
    dynamic jsonData = jsonDecode(response.body);
    String message = '';
    if (jsonData['errors'] != null) {
      Map<String, dynamic> errors = jsonData['errors'];
      String fieldName = errors.keys.first;
      String errorValue = errors[fieldName][0];
      message = '$fieldName $errorValue';
    }
    if (response.statusCode == 200) {
      return true;
    } else if (response.statusCode == 403) {
      throw message;
    } else {
      throw message;
    }
  }

  Future fetchAllTags() async {
    String url = ApiConstant.ALL_POPULAR_TAGS;
    http.Response response = await UserClient.instance.doGet(url);
    // Map<String, dynamic> jsonData = json.decode(response.body);
    // if (response.statusCode == 401) {}
    if (response.statusCode == 200) {
      List<dynamic> jsonData = json.decode(response.body)["tags"];
      List<String> tagsList = List.from(jsonData.map((tagData) {
        return tagData.toString();
      }));
      return tagsList;
    } else {
      throw Exception("Failed to fetch tags");
    }
  }

  Future fetchSearchTags(String title) async {
    Box<UserAccessData>? detailModel = await hiveStore.isExistUserAccessData();
    String url = ApiConstant.ARTICLE_BY_TAG + title;
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    // print(totalCount);
    // Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      List<dynamic> data = jsonData["articles"];
      List<AllArticlesModel> s =
          List.from((data).map((e) => AllArticlesModel.fromJson(e)));
      return s;
    } else {
      throw Exception();
    }
  }

  Future likeArticle(String slug) async {
    try {
      String url = ApiConstant.LIKE_ARTICLE + slug + "/favorite";
      print('[likeArticle] URL: $url');

      Box<UserAccessData>? detailModel = await hiveStore.isExistUserAccessData();
      if (detailModel == null || detailModel.values.isEmpty) {
        throw Exception('No user session found');
      }

      http.Response response = await http.post(
        Uri.parse(url),
        headers: {
          "content-type": "application/json",
          "Authorization": "Token ${detailModel.values.first.token}"
        },
        body: jsonEncode({}), // Send empty JSON body
      );

      print('[likeArticle] Status: ${response.statusCode}');
      print('[likeArticle] Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        throw Exception('Failed to like article: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('[likeArticle] Error: $e');
      rethrow;
    }
  }

  Future removeLikeArticle(String slug) async {
    try {
      String url = ApiConstant.LIKE_ARTICLE + slug + "/favorite";
      print('[removeLikeArticle] URL: $url');
      http.Response response = await UserClient.instance.doDelete(url);
      print('[removeLikeArticle] Status: ${response.statusCode}');
      print('[removeLikeArticle] Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        throw Exception('Failed to unlike article: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('[removeLikeArticle] Error: $e');
      rethrow;
    }
  }

  Future followUser(String username) async {
    try {
      String url = ApiConstant.FOLLOW_USER + username + "/follow";
      print('[followUser] URL: $url');

      Box<UserAccessData>? detailModel = await hiveStore.isExistUserAccessData();
      if (detailModel == null || detailModel.values.isEmpty) {
        throw Exception('No user session found');
      }

      http.Response response = await http.post(
        Uri.parse(url),
        headers: {
          "content-type": "application/json",
          "Authorization": "Token ${detailModel.values.first.token}"
        },
        body: jsonEncode({}), // Send empty JSON body
      );

      print('[followUser] Status: ${response.statusCode}');
      print('[followUser] Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        throw Exception('Failed to follow user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('[followUser] Error: $e');
      rethrow;
    }
  }

  Future unFollowUser(String username) async {
    try {
      String url = ApiConstant.FOLLOW_USER + username + "/follow";
      print('[unFollowUser] URL: $url');
      http.Response response = await UserClient.instance.doDelete(url);
      print('[unFollowUser] Status: ${response.statusCode}');
      print('[unFollowUser] Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      } else {
        throw Exception('Failed to unfollow user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('[unFollowUser] Error: $e');
      rethrow;
    }
  }
}