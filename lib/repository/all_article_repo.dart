import 'dart:convert';
import 'package:think/config/constant.dart';
import 'package:think/config/hive_store.dart';
import 'package:think/model/all_article_model.dart';
import 'package:think/model/comment_model.dart';
import 'package:think/model/user_model.dart';
import 'package:think/services/user_client.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;

abstract class AllArticlesRepo {
  Future<List<AllArticlesModel>> getAllArticlesData({int offset, int limit});
  Future<List<AllArticlesModel>> getYourFeedData({int offset, int limit});
  Future<List<CommentModel>> getComment(String slug);
  Future<dynamic> fetchAllTags();
  Future<dynamic> fetchSearchTags(String title);
  Future<dynamic> likeArticle(String slug);
  Future<dynamic> removeLikeArticle(String slug);
}

class AllArticlesImpl extends AllArticlesRepo {
  @override
  Future<List<AllArticlesModel>> getAllArticlesData({
    int? offset,
    int? limit,
  }) async {
    String url = "${ApiConstant.ALL_ARTICLES}?offset=$offset&limit=$limit";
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
      List<AllArticlesModel> s = List.from(
        (data).map((e) => AllArticlesModel.fromJson(e)),
      );
      return s;
    } else {
      throw Exception();
    }
  }

  @override
  Future<List<AllArticlesModel>> getYourFeedData({
    int? offset,
    int? limit,
  }) async {
    String url = "${ApiConstant.YOUR_FEED}?offset=$offset&limit=$limit";
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 401) {
      dynamic data = response.body;
      return data;
    }
    if (response.statusCode == 200) {
      List<dynamic> data = jsonData["articles"];
      List<AllArticlesModel> s = List.from(
        (data).map((e) => AllArticlesModel.fromJson(e)),
      );
      return s;
    } else {
      throw Exception();
    }
  }

  @override
  Future<List<CommentModel>> getComment(String slug) async {
    String url =
        "${ApiConstant.BASE_COMMENT_URL}/$slug${ApiConstant.END_COMMENT_URL}";
    // print(url);
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    // dynamic jsonData =jsonDecode(response.body);
    if (response.statusCode == 200) {
      // dynamic data = jsonDecode(jsonData);
      List<dynamic> data = jsonData["comments"];
      // print(data);
      List<CommentModel> s = List<CommentModel>.from(
        data.map((e) => CommentModel.fromJson(e as Map<String, dynamic>)),
      );
      return s;
    } else {
      throw Exception();
    }
  }

  @override
  Future fetchAllTags() async {
    String url = ApiConstant.ALL_POPULAR_TAGS;
    http.Response response = await UserClient.instance.doGet(url);
    // Map<String, dynamic> jsonData = json.decode(response.body);
    // if (response.statusCode == 401) {}
    if (response.statusCode == 200) {
      List<dynamic> jsonData = json.decode(response.body)["tags"];
      List<String> tagsList = List.from(
        jsonData.map((tagData) {
          return tagData.toString();
        }),
      );
      return tagsList;
    } else {
      throw Exception("Failed to fetch tags");
    }
  }

  @override
  Future fetchSearchTags(String title) async {
    await hiveStore.isExistUserAccessData();
    String url = ApiConstant.ARTICLE_BY_TAG + title;
    http.Response response = await UserClient.instance.doGet(url);
    Map<String, dynamic> jsonData = json.decode(response.body);
    // print(totalCount);
    // Map<String, dynamic> jsonData = json.decode(response.body);
    if (response.statusCode == 200) {
      List<dynamic> data = jsonData["articles"];
      List<AllArticlesModel> s = List.from(
        (data).map((e) => AllArticlesModel.fromJson(e)),
      );
      return s;
    } else {
      throw Exception();
    }
  }

  @override
  Future likeArticle(String slug) async {
    Box<UserAccessData>? detailModel = await hiveStore.isExistUserAccessData();
    String url = "${ApiConstant.LIKE_ARTICLE}$slug/favorite";
    // print(url);
    http.Response response = await http.post(
      Uri.parse(url),
      headers: {
        "content-type": "application/json",
        "Authorization": "Bearer ${detailModel!.values.first.token}",
      },
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to like article');
    }
  }

  @override
  Future removeLikeArticle(String slug) async {
    String url = "${ApiConstant.LIKE_ARTICLE}$slug/favorite";
    // print(url);
    http.Response response = await UserClient.instance.doDelete(url);
    // print(response.body);
    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to unlike article');
    }
  }
}
