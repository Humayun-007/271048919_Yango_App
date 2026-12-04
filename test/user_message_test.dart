import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yango/utils/user_message.dart';

void main() {
  test('network errors use clear wording', () {
    expect(
      userMessage(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
        fallback: 'Fallback',
      ),
      'Connection unavailable. Reconnect and try again.',
    );
  });
  test('business validation is retained', () {
    expect(
      userMessage(
        StateError('Finish or cancel your current ride first.'),
        fallback: 'Fallback',
      ),
      'Finish or cancel your current ride first.',
    );
  });
  test('unexpected details are not exposed', () {
    expect(
      userMessage(Exception('internal exception'), fallback: 'Try again.'),
      'Try again.',
    );
  });
  test('timeouts are explained', () {
    expect(
      userMessage(TimeoutException('timeout'), fallback: 'Fallback'),
      'The request timed out. Check your connection and try again.',
    );
  });
}
