import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, this.statusCode});

  factory ApiException.fromDioException(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
        return ApiException(message: 'انتهت مهلة الاتصال، يرجى المحاولة مرة أخرى.');
      case DioExceptionType.sendTimeout:
        return ApiException(message: 'انتهت مهلة الإرسال، يرجى المحاولة مرة أخرى.');
      case DioExceptionType.receiveTimeout:
        return ApiException(message: 'انتهت مهلة الاستقبال، يرجى المحاولة مرة أخرى.');
      case DioExceptionType.badCertificate:
        return ApiException(message: 'شهادة اتصال غير صالحة.');
      case DioExceptionType.badResponse:
        return ApiException.fromResponse(
          dioException.response?.statusCode,
          dioException.response?.data,
        );
      case DioExceptionType.cancel:
        return ApiException(message: 'تم إلغاء الطلب.');
      case DioExceptionType.connectionError:
        return ApiException(message: 'لا يوجد اتصال بالإنترنت.');
      case DioExceptionType.unknown:
        return ApiException(message: 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى.');
    }
  }

  factory ApiException.fromResponse(int? statusCode, dynamic data) {
    String errorMessage = 'حدث خطأ غير متوقع.';
    
    // Check if the backend sent a specific error message
    if (data != null && data is Map<String, dynamic> && data['error'] != null) {
       errorMessage = data['error'].toString();
    } else {
      switch (statusCode) {
        case 400:
          errorMessage = 'طلب غير صالح، يرجى التحقق من البيانات المدخلة.';
          break;
        case 401:
          errorMessage = 'غير مصرح لك، يرجى تسجيل الدخول مجدداً.';
          break;
        case 403:
          errorMessage = 'ليس لديك الصلاحية للوصول إلى هذه البيانات.';
          break;
        case 404:
          errorMessage = 'لم يتم العثور على البيانات المطلوبة.';
          break;
        case 500:
          errorMessage = 'حدث خطأ في الخادم، يرجى المحاولة لاحقاً.';
          break;
        case 502:
          errorMessage = 'بوابة اتصال غير صالحة.';
          break;
        case 503:
          errorMessage = 'الخدمة غير متوفرة حالياً.';
          break;
        default:
          errorMessage = 'حدث خطأ غير متوقع (الرمز: \$statusCode).';
      }
    }

    return ApiException(message: errorMessage, statusCode: statusCode);
  }

  @override
  String toString() {
    return message;
  }
}
