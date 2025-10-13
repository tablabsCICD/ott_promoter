import 'dart:ui';

import 'package:fluttertoast/fluttertoast.dart';

void showToast(String message) {
  Fluttertoast.showToast(
    msg: message,
    toastLength:
        Toast.LENGTH_SHORT, // Toast duration: LENGTH_SHORT or LENGTH_LONG
    gravity: ToastGravity.BOTTOM, // Toast position: TOP, CENTER, or BOTTOM
    backgroundColor: const Color(0xFF616161), // Customize the background color
    textColor: const Color(0xFFFFFFFF), // Customize the text color
    fontSize: 16.0, // Font size of the message
  );
}
