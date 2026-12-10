class RootCheckException implements Exception {
  const RootCheckException(this.message);
  final String message;

  @override
  String toString() => 'RootCheckException: $message';
}