class ProfileModel {
  User? user;

  ProfileModel({this.user});

  ProfileModel.fromJson(Map<String, dynamic> json) {
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    return data;
  }
}

class User {
  String? email;
  String? username;
  String? bio;
  String? image;
  String? password;
  bool? following;

  User({
    this.email,
    this.username,
    this.bio,
    this.image,
    this.password,
    this.following,
  });

  User.fromJson(Map<String, dynamic> json) {
    email = json['email'];
    username = json['username'];
    bio = json['bio'];
    image = json['image'];
    password = json['password'];
    following = json['following'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.email != null) data['email'] = this.email;
    if (this.username != null) data['username'] = this.username;
    if (this.bio != null) data['bio'] = this.bio;
    if (this.image != null) data['image'] = this.image;
    if (this.password != null) data['password'] = this.password;
    return data;
  }
}
