import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

String userMessage(Object error, {required String fallback}) {
  if (error is StateError) return error.message;
  if (error is TimeoutException) {
    return 'The request timed out. Check your connection and try again.';
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'unavailable':
      case 'network-request-failed':
      case 'deadline-exceeded':
        return 'Connection unavailable. Reconnect and try again.';
      case 'permission-denied':
      case 'unauthenticated':
        return 'Access could not be confirmed. Sign in again if needed.';
      case 'not-found':
        return 'This record is no longer available.';
      case 'aborted':
      case 'failed-precondition':
        return 'The record may have changed. Refresh and try again.';
    }
  }
  return fallback;
}
