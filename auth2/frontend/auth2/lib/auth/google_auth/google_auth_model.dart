class GoogleAuthModel {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final String? idToken;

  GoogleAuthModel({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.idToken,
  });
}