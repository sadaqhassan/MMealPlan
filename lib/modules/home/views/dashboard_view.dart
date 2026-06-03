import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mmealplan/modules/home/controllers/home_controller.dart';
import 'package:mmealplan/modules/home/views/home_view.dart';
import 'package:mmealplan/modules/meal_planner/views/meal_planner_view.dart';
import 'package:mmealplan/modules/profile/views/profile_view.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    final List<Widget> pages = [
      const HomeView(),
      const MealPlannerView(),
      const ProfileView(),
    ];

    return Scaffold(
      body: Obx(() => IndexedStack(
            index: homeController.selectedIndex.value,
            children: pages,
          )),
      bottomNavigationBar: Obx(() => NavigationBar(
            selectedIndex: homeController.selectedIndex.value,
            onDestinationSelected: homeController.changeTabIndex,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_filled),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month_rounded),
                label: 'Meals',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          )),
    );
  }
}
