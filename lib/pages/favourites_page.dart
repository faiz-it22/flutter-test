
import 'package:flutter/material.dart';
import 'package:flutter_application_1/state/app_state.dart';
import 'package:provider/provider.dart';



class FavouritesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var appState = context.watch<MyAppState>();

    if (appState.favouriteList.isEmpty) {
      return Center(child: Text('No favorites yet.'));
    }

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'You have '
            '${appState.favouriteList.length} favorites:',
          ),
        ),
        for (var pair in appState.favouriteList)
          ListTile(
            leading: Icon(Icons.favorite),
            title: Text(pair.asLowerCase),
          ),
      ],
    );
  }
}