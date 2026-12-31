/// Sends a support request.
///
/// TODO: replace the body with a real API call (your backend, Firebase,
/// an email service...). For now it only simulates a short network delay.
class SupportService {
  SupportService._();

  static Future<void> submit({
    required String topic,
    required String message,
    required String email,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
  }
}
