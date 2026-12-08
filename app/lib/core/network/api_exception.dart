/// 统一异常：所有用户可见错误都包含「发生了什么 + 可以怎么做」。
sealed class AppException implements Exception {
  const AppException({required this.code, required this.userMessage, this.cause});

  final String code;
  final String userMessage;
  final Object? cause;

  @override
  String toString() => '$code: $userMessage';
}

class NetworkException extends AppException {
  const NetworkException({
    super.code = 'O1_TIMEOUT',
    super.userMessage = '网络超时，请检查网络后重试',
    super.cause,
  });
}

class RateLimitException extends AppException {
  const RateLimitException({
    super.code = 'O1_RATE_LIMIT',
    super.userMessage = '请求过于频繁，正在使用缓存数据',
    super.cause,
  });
}

class HttpException extends AppException {
  const HttpException({
    super.code = 'O1_HTTP',
    super.userMessage = '数据服务暂时不可用，请稍后重试',
    super.cause,
  });
}

class ParseException extends AppException {
  const ParseException({
    super.code = 'O1_PARSE',
    super.userMessage = '数据格式异常，请稍后重试',
    super.cause,
  });
}

class EmptyDataException extends AppException {
  const EmptyDataException({
    super.code = 'O1_EMPTY',
    super.userMessage = '暂无数据',
    super.cause,
  });
}

class ValidationException extends AppException {
  const ValidationException({
    super.code = 'VALIDATION',
    required super.userMessage,
    super.cause,
  });
}
