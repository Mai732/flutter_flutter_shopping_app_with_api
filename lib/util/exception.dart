class ApiException implements Exception {
  String? message;
  
  ApiException(this.message) {
    if (message == 'Failed to authenticate.') {
      message = 'Password or username is incorrect';
    }
  }
  
  @override
  String toString() => message ?? 'Unknown error occurred';
}