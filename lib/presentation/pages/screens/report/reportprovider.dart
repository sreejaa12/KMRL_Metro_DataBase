import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

class ReportProvider extends ChangeNotifier {
  File? image;
  String? selectedCategory;
  String? role;
  String locationText = "";
  bool isLoadingLocation = false;

  final titleController = TextEditingController();
  final descController = TextEditingController();

  /// Pick image from camera
  Future<void> takePhoto() async {
    try {
      final pickedImage = await ImagePicker().pickImage(source: ImageSource.camera);
      if (pickedImage == null) return;

      image = File(pickedImage.path);
      notifyListeners();

      await getCurrentLocation();
    } catch (e) {
      debugPrint("Camera error: $e");
    }
  }

  /// Get current location + address
  Future<void> getCurrentLocation() async {
    isLoadingLocation = true;
    notifyListeners();

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        isLoadingLocation = false;
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          isLoadingLocation = false;
          notifyListeners();
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        isLoadingLocation = false;
        notifyListeners();
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation,
      );

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);

      String address = "";
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        address =
            "${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
      }

      locationText =
          "Lat: ${position.latitude}, Lng: ${position.longitude}\n$address";
    } catch (e) {
      debugPrint("Failed to get location: $e");
    } finally {
      isLoadingLocation = false;
      notifyListeners();
    }
  }

  /// Select category
  void selectCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  /// Select role
  void selectRole(String? value) {
    role = value;
    notifyListeners();
  }

  /// Submit report
  bool submitReport(BuildContext context) {
    if (selectedCategory == null ||
        titleController.text.isEmpty ||
        descController.text.isEmpty ||
        locationText.isEmpty ||
        image == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Please fill all fields, capture photo, and add location"),
        backgroundColor: Colors.red,
      ));
      return false;
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text("Report submitted successfully!"),
      backgroundColor: Colors.green,
    ));
    return true;
  }
}
