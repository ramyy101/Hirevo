import 'package:firebase_auth/firebase_auth.dart';
import 'package:dio/dio.dart';

class ApiClient {
  late final Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: const String.fromEnvironment(
          'API_URL',
          defaultValue: 'http://10.0.2.2:5047',
        ),
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, next) async {
          try {
            final token = await FirebaseAuth.instance.currentUser?.getIdToken();
            if (token != null) o.headers["Authorization"] = "Bearer $token";
            next.next(o);
          } catch (e) {
            next.reject(DioException(requestOptions: o, error: e));
          }
        },
      ),
    );
  }
}
