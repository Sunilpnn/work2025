# openapi.api.GoogleAuthControllerApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**googleLogin**](GoogleAuthControllerApi.md#googlelogin) | **POST** /api/auth/google | 


# **googleLogin**
> JsonObject googleLogin(googleLoginRequest)



### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getGoogleAuthControllerApi();
final GoogleLoginRequest googleLoginRequest = ; // GoogleLoginRequest | 

try {
    final response = api.googleLogin(googleLoginRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoogleAuthControllerApi->googleLogin: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **googleLoginRequest** | [**GoogleLoginRequest**](GoogleLoginRequest.md)|  | [optional] 

### Return type

[**JsonObject**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

