import 'package:Maaliyad/pages/add_page.dart';
import 'package:Maaliyad/pages/home.dart';
import 'package:Maaliyad/pages/ovarview_page.dart';
import 'package:Maaliyad/pages/profile_page.dart';
import 'package:flutter/material.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int selectIndex = 0;
  final List<Widget> _pages = [
    Home(),
    AddPage(),
    OverviewPage(),
    ProfilePage(),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[selectIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        elevation: 0,
        currentIndex: selectIndex,
        selectedItemColor: Color(0xff7FFC01),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            selectIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: "Home",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Add"),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: "Overview",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
