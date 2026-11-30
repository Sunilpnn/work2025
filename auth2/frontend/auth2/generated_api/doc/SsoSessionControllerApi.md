# openapi.api.SsoSessionControllerApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**ssoDetails**](SsoSessionControllerApi.md#ssodetails) | **GET** /sso-details | 


# **ssoDetails**
> BuiltMap<String, JsonObject?> ssoDetails()



### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getSsoSessionControllerApi();

try {
    final response = api.ssoDetails();
    print(response);
} on DioException catch (e) {
    print('Exception when calling SsoSessionControllerApi->ssoDetails: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BuiltMap&lt;String, JsonObject?&gt;**](JsonObject.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

