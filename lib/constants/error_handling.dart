import 'dart:convert';

import 'package:flutter_application_1/constants/utils.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void httpErrorHandle({
  required http.Response response,
  required BuildContext context,
  required VoidCallback onSuccess,
}) {
  switch (response.statusCode) {
    case 200:
      // Check if response body is not empty before parsing
      if (response.body.isNotEmpty) {
        try {
          onSuccess();
        } catch (e) {
          showSnackBar(context, 'Error parsing response: $e');
        }
      } else {
        showSnackBar(context, 'Empty response from server');
      }
      break;
    case 400:
      try {
        if (response.body.isNotEmpty) {
          showSnackBar(context, jsonDecode(response.body)['msg']);
        } else {
          showSnackBar(context, 'Bad request');
        }
      } catch (e) {
        showSnackBar(context, 'Error parsing error response');
      }
      break;
    case 500:
      try {
        if (response.body.isNotEmpty) {
          showSnackBar(context, jsonDecode(response.body)['error']);
        } else {
          showSnackBar(context, 'Internal server error');
        }
      } catch (e) {
        showSnackBar(context, 'Error parsing error response');
      }
      break;
    default:
      showSnackBar(context, response.body.isNotEmpty ? response.body : 'Unknown error occurred');
  }
}
