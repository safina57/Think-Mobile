class ApiConstant {
  // Use 10.0.2.2 for Android emulator to access host machine's localhost
  // Use localhost for iOS simulator or web
  /*#1*/ static const BASE_URL = "http://localhost:3000"; // Use localhost for web/iOS, 10.0.2.2 for Android emulator
  /*#2*/ static const SUB_URL = "/api";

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
  /*#12*/
  static const MY_ARTICLES = "$BASE_URL$SUB_URL/articles";
  /*#13*/
  static const MY_FAVORITE_ARTICLES = "$BASE_URL$SUB_URL/articles";
  /*#14*/
  static const ADD_ARTICLE = "$BASE_URL$SUB_URL/articles";
  /*#15*/
  static const GET_ARTICLE = "$BASE_URL$SUB_URL/articles";
  /*#16*/
  static const UPDATE_ARTICLE = "$BASE_URL$SUB_URL/articles";
  /*#17*/
  static const USER_PROFILE = "$BASE_URL$SUB_URL/user";
  /*#18*/
  static const UPDATE_USER = "$BASE_URL$SUB_URL/user";
  /*#19*/
  static const FOLLOW_USER = "$BASE_URL$SUB_URL/profiles/";
  /*#20*/
  static const ARTICLE_ANSWER = "$BASE_URL$SUB_URL/articles/";
  // Usage: ARTICLE_ANSWER + "{slug}" + "/answer" (POST, streaming)
}

const String NO_INTERNET =
    "think app is not responding to server. Check your internet connection or try again later.";
