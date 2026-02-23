import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';

class MyAppState extends ChangeNotifier {
  var current = WordPair.random();

  void getNext() {
    current = WordPair.random();
    notifyListeners();
  }

  var favouriteList = <WordPair>[];

  void toggleFav() {
    if (favouriteList.contains(current)) {
      favouriteList.remove(current);
    } else {
      favouriteList.add(current);
    }

    notifyListeners();
  }
}
