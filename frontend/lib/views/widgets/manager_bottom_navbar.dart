import 'package:flutter/material.dart';
import 'package:prbd_2526_g01/views/pages/restaurant_management_reservations.dart';
import 'package:prbd_2526_g01/views/pages/restaurant_management_services.dart';
import 'package:prbd_2526_g01/views/pages/restaurant_management_tables.dart';

class ManagerBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final int restaurantId;
  final String restaurantName;

  const ManagerBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.restaurantId,
    required this.restaurantName,
  });

  void _onTabTapped(BuildContext context, int index) {
    if (index == currentIndex) return;


    Widget destinationPage;

    switch (index) {
      case 0:
        destinationPage = RestaurantManagementReservationsPage(
          restaurantId: restaurantId,
          restaurantName: restaurantName,
        );
        break;
      case 1:
        destinationPage = RestaurantManagementServicesPage(
          restaurantId: restaurantId,
          restaurantName: restaurantName,
        );
        break;
      case 2:
        destinationPage = RestaurantManagementTablesPage(
          restaurantId: restaurantId,
          restaurantName: restaurantName,
        );
        break;
      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => destinationPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: (index) => _onTabTapped(context, index),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Réservations'),
        BottomNavigationBarItem(icon: Icon(Icons.schedule), label: 'Services'),
        BottomNavigationBarItem(icon: Icon(Icons.table_restaurant), label: 'Tables'),
      ],
    );
  }
}