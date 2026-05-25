import 'package:flutter/material.dart';

import 'app.dart';
import 'injection/service_locator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ServiceLocator.instance.init();
  runApp(const ChatApp());
}
