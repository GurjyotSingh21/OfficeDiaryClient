

import 'package:flutter/material.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

void showAwesomeSnackBar(
  BuildContext context,
  String title,
  String message,
  ContentType contentType,
) {
  
  final awesomeSnackbarContent = AwesomeSnackbarContent(
    title: title,
    message: message,
    contentType: contentType,
  );

  
  final snackBar = SnackBar(
    
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    content: awesomeSnackbarContent,
  );

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}