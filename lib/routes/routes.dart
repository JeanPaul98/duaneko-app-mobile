import 'package:duaneko_2/views/actu/detail_maps_screen.dart';
import 'package:get/get.dart';
import '../views/authentification/sign_in_screen.dart';
import '../views/authentification/sign_up_screen.dart';
import '../views/home_screen.dart';
import '../views/welcome/sign_in_or_up.dart';
import '../views/welcome/welcome_page_first.dart';
import '../views/welcome/welcome_page_second.dart';
import '../views/welcome/welcome_page_third.dart';

List<GetPage<dynamic>> appRoutes() => [
      GetPage(name: '/home1', page: () => const WelcomePageFirst()),
      GetPage(name: '/home2', page: () => const WelcomePageSecond()),
      GetPage(name: '/home3', page: () => const WelcomePageSecond()),
      GetPage(name: '/SignInUp', page: () => const WelcomePageThird()),
      GetPage(name: '/connexion', page: () => const SignInScreen()),
      GetPage(name: '/inscription', page: () => const SignUpScreen()),
      GetPage(name: '/home', page: () => const HomeScreen()),
    ];
