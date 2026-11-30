enum MonetizationError {
  sessionExpired,
  insufficientGems,
  alreadyOwned,
  notFound,
  connection,
  paymentRejected,
  unknown,
}

class MonetizationException implements Exception {
  final MonetizationError error;
  const MonetizationException(this.error);
}
