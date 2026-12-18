import 'package:flutter/material.dart';

const grey = Color(0xFFADADAD);
const surface = Color(0xFF202020);

double screenWidth(BuildContext context) {
  return MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1);
}
