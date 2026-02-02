class ApiConstant {
  // Use 10.0.2.2 for Android emulator to access host machine's localhost
  // Use localhost for iOS simulator or web
  /*#1*/
  static const BASE_URL = "http://10.0.2.2:3000"; // Changed from localhost
  /*#2*/
  static const SUB_URL = "/api";

  /*#3*/
  static const LOGIN = BASE_URL + SUB_URL + "/users/login";
  /*#4*/
  static const REGISTER = BASE_URL + SUB_URL + "/users";

  /*#5*/
  static const ALL_ARTICLES = "$BASE_URL$SUB_URL/articles";
  /*#6*/
  static const YOUR_FEED = "$BASE_URL$SUB_URL/articles/feed";
  /*#7*/
  static const BASE_COMMENT_URL = "$BASE_URL$SUB_URL/articles";
  /*#8*/
  static const END_COMMENT_URL = "/comments";
  /*#9*/
  static const ALL_POPULAR_TAGS = "$BASE_URL$SUB_URL/tags";
  /*#10*/
  static const ARTICLE_BY_TAG = "$BASE_URL$SUB_URL/articles?tag=";
  /*#11*/
  static const LIKE_ARTICLE = "$BASE_URL$SUB_URL/articles/";
}

const String NO_INTERNET =
    "think app is not responding to server. Check your internet connection or try again later.";
