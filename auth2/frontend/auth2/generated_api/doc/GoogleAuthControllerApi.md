# openapi.api.GoogleAuthControllerApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**authenticateWithGoogle**](GoogleAuthControllerApi.md#authenticatewithgoogle) | **POST** /api/auth/google | 


# **authenticateWithGoogle**
> JsonObject authenticateWithGoogle(requestBody)



### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getGoogleAuthControllerApi();
final BuiltMap<String, String> requestBody = ; // BuiltMap<String, String> | 

try {
    final response = api.authenticateWithGoogle(requestBody);
    print(response);
} on DioException catch (e) {
    print('Exception when calling GoogleAuthControllerApi->authenticateWithGoogle: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **requestBody** | [**BuiltMap&lt;String, String&gt;**](String.md)|  | 

### Return type

[**JsonObject**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: */*

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

