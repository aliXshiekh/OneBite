import 'package:another_flushbar/flushbar.dart';
import 'package:another_flushbar/flushbar_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Utils {
  static changeFocus(BuildContext context, currentFocus, nextFocus) {
    FocusScope.of(context).requestFocus(nextFocus);
  }

  static flushToastSuccess(BuildContext context,String message) {
    showFlushbar(
      context: context,
      flushbar: Flushbar(
        margin: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(12),
        backgroundColor: Colors.black87,
        flushbarPosition: FlushbarPosition.TOP,
        flushbarStyle: FlushbarStyle.FLOATING,
        duration: const Duration(seconds: 3),

        icon: const Icon(
          Icons.check_circle_outline,
          color: Colors.greenAccent,
          size: 28,
        ),

        messageText: Text(
          message,
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
      )..show(context),
    );
  }

  static flushToastError(BuildContext context, String message) {
    showFlushbar(
      context: context,
      flushbar: Flushbar(
        margin: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(12),
        backgroundColor: Colors.black87,
        flushbarPosition: FlushbarPosition.TOP,
        flushbarStyle: FlushbarStyle.FLOATING,
        duration: const Duration(seconds: 3),
        icon: const Icon(Icons.error, color: Colors.redAccent, size: 28),
        messageText: Text(
          message,
          style: const TextStyle(fontSize: 14, color: Colors.white70),
        ),
      )..show(context),
    );
  }
}
