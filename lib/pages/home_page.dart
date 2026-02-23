import 'package:flutter/material.dart';
import 'package:flutter_application_1/auth/auth_provider.dart';
import 'package:flutter_application_1/components/base_scaffold.dart';
import 'package:flutter_application_1/pages/bluetooth_devices_page.dart';
import 'package:flutter_application_1/pages/favourites_page.dart';
import 'package:flutter_application_1/pages/generator_page.dart';
import 'package:flutter_application_1/pages/login_page.dart';
import 'package:provider/provider.dart';

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  var selectedIndex = 0;
  
  final List<String> titles = ["Names", "Favourites", "Bluetooth"];
  @override
  Widget build(BuildContext context) {
    Widget page;
    switch (selectedIndex) {
      case 0:
        page = GeneratorPage();
        break;
      case 1:
        page = FavouritesPage();
        break;
      case 2:
        page = DevicesPage();
        break;
      default:
        throw UnimplementedError('no widget for $selectedIndex');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return AppBaseScaffold(
          title: titles[selectedIndex], 
          body: Row(
            children: [
              SafeArea(
                child: NavigationRail(
                  extended: false,
                  destinations: [
                    NavigationRailDestination(
                      icon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite),
                      label: Text('Favorites'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.bluetooth),
                      label: Text('Bluetooth Devices'),
                    ),
                     NavigationRailDestination(
                      icon: Icon(Icons.logout),
                      label: Text('Log out'),
                      
                    ),
                  ],
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (value) {
                    if(value == 3){
                        context
              .read<AuthProvider>()
              .logout();
                    }else{
                    setState(() {
                      selectedIndex = value;
                    });}
                  },
                ),
              ),
              Expanded(
                child: Container(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: page,
                ),
              ),
            ],
          ));
        
      },
    );
  }
}