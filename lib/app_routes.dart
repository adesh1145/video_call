import 'package:get/get.dart';
import 'package:video_call/features/call_screen/call_binding.dart';
import 'package:video_call/features/call_screen/call_screen.dart';
import 'package:video_call/features/home/home_binding.dart';
import 'package:video_call/features/home/home_screen.dart';

class Routes {
  static const home = '/';
  static const callScreen = '/callScreen';
}

class AppPages {
  static final pages = [
    GetPage(
      name: Routes.home,
      page: () => HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.callScreen,
      page: () => CallScreen(),
      binding: CallBinding(),
    ),
  ];
}
