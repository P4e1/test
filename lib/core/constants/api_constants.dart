class ApiConstants {
  // Base URL
  static const String baseUrl = 'http://109.195.179.2:23422/';
  
  // Auth Endpoints
  static const String sendCode = 'auth/send-code';
  static const String verifyCode = 'auth/verify-code';
  
  // User Endpoints
  static const String userMe = 'api/v1/users/me';
  
  // Car Endpoints
  static const String cars = 'api/v1/cars/';
  
  // Headers
  static const String acceptHeader = 'application/json';
  static const String authHeader = 'Authorization';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
