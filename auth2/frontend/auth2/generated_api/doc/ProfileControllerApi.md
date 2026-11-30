# openapi.api.ProfileControllerApi

## Load the API package
```dart
import 'package:openapi/api.dart';
```

All URIs are relative to *http://localhost:8080*

Method | HTTP request | Description
------------- | ------------- | -------------
[**home**](ProfileControllerApi.md#home) | **GET** / | 
[**profile**](ProfileControllerApi.md#profile) | **GET** /profile | 


# **home**
> String home()



### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getProfileControllerApi();

try {
    final response = api.home();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfileControllerApi->home: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

**String**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **profile**
> String profile()



### Example
```dart
import 'package:openapi/api.dart';

final api = Openapi().getProfileControllerApi();

try {
    final response = api.profile();
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProfileControllerApi->profile: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

**String**

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: */*

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

