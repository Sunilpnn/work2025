import 'package:test/test.dart';
import 'package:openapi/openapi.dart';


/// tests for GoogleAuthControllerApi
void main() {
  final instance = Openapi().getGoogleAuthControllerApi();

  group(GoogleAuthControllerApi, () {
    //Future<JsonObject> authenticateWithGoogle(BuiltMap<String, String> requestBody) async
    test('test authenticateWithGoogle', () async {
      // TODO
    });

  });
}
