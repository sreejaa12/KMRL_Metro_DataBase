import 'package:flutter/material.dart';

class DocumentStats extends ChangeNotifier {
  int awaitingReview = 0;
  int approved = 0;
  int newDirectives = 0;
  int actionRequired = 0;

  void addDocument() {
    awaitingReview++;
    notifyListeners();
  }

  void approveDocument() {
    if (awaitingReview > 0) awaitingReview--;
    approved++;
    notifyListeners();
  }

  void markPending() {
    if (awaitingReview > 0) awaitingReview--;
    actionRequired++;
    notifyListeners();
  }

  void addDirective() {
    newDirectives++;
    notifyListeners();
  }
}
