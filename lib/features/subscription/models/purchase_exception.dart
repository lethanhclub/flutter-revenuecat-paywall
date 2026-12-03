/// Errors the subscription layer can surface to the rest of the app.
///
/// Repositories translate SDK-specific errors into these, so the cubit can
/// react without knowing which purchase provider is used.
sealed class PurchaseException implements Exception {
  const PurchaseException(this.message);

  /// A short, user-facing message.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The user closed the store sheet. Not an error from the user's point of view.
class PurchaseCancelled extends PurchaseException {
  const PurchaseCancelled() : super('Purchase cancelled.');
}

class PurchaseNetworkError extends PurchaseException {
  const PurchaseNetworkError()
    : super('No internet connection. Please check your network and try again.');
}

class PurchaseFailed extends PurchaseException {
  const PurchaseFailed([super.message = 'Something went wrong. Please try again.']);
}
