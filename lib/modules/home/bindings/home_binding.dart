import 'package:get/get.dart';
import 'package:mmealplan/modules/home/controllers/home_controller.dart';
import 'package:mmealplan/modules/meal_planner/controllers/meal_planner_controller.dart';
import 'package:mmealplan/modules/profile/controllers/profile_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<HomeController>(HomeController(), permanent: true);
    Get.put<MealPlannerController>(MealPlannerController(), permanent: true);
    Get.put<ProfileController>(ProfileController(), permanent: true);
  }
}
