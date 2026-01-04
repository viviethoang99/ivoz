import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ivoz/network/dio_client.dart';

/// Dio Client Provider - Singleton instance
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});
