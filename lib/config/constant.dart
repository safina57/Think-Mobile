  class ApiConstant {
  // Use 10.0.2.2 for Android emulator to access host machine's localhost
  // Use localhost for iOS simulator or web
  /*#1*/ static const BASE_URL = "http://10.0.2.2:3000"; // Changed from localhost
  /*#2*/ static const SUB_URL = "/api";

  /*#3*/ static const LOGIN = BASE_URL + SUB_URL + "/users/login";
  /*#4*/ static const REGISTER = BASE_URL + SUB_URL + "/users";
}


const String NO_INTERNET =
    "think app is not responding to server. Check your internet connection or try again later.";