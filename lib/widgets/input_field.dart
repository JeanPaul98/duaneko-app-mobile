import 'package:duaneko_2/constants/constants.dart';
import 'package:flutter/material.dart';

Widget InputField(String hinText, TextEditingController controller) {
  var border = OutlineInputBorder(
    borderSide: BorderSide(width: 1, color: kPrimaryLightColor),
  );
  return TextFormField(
    controller: controller,
    decoration: InputDecoration(
      focusedBorder: border,
      hintText: hinText,
    ),
  );
}
