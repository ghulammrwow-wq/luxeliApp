class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
}

class ServerException extends NetworkException {
  ServerException(super.message);
}

class CacheException extends NetworkException {
  CacheException(super.message);
}

