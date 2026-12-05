import 'package:url_launcher/url_launcher.dart';

class UpiService {

  static Future<bool> pay({
    required String upiId,
    required String receiverName,
    required double amount,
    required String transactionId,
  }) async {

    final uri = Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: {
        'pa': upiId,
        'pn': receiverName,
        'am': amount.toStringAsFixed(2),
        'cu': 'INR',
        'tn': 'Owes payment',
        'tr': transactionId,
      },
    );

    try {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      print('UPI launch error: $e');
      return false;
    }
  }
}