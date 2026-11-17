import 'package:dio/dio.dart';

class NetworkFailure {
  final String message;

  const NetworkFailure(this.message);
}

class ErrorHandler {
  static String handleError(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Koneksi timeout. Coba lagi.';

        case DioExceptionType.connectionError:
          return 'Tidak ada koneksi internet.';

        case DioExceptionType.badResponse:
          return 'Server mengalami masalah.';

        default:
          return 'Terjadi kesalahan jaringan.';
      }
    }

    return 'Terjadi kesalahan yang tidak diketahui.';
  }
}
