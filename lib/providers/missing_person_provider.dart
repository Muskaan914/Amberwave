import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:io';
import '../models/missing_person_model.dart';

class MissingPersonProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  List<MissingPerson> _missingPersons = [];
  List<SOSAlert> _sosAlerts = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  List<MissingPerson> get missingPersons => _missingPersons;
  List<SOSAlert> get sosAlerts => _sosAlerts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  Future<void> loadMissingPersons() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final snapshot = await _firestore
          .collection('missing_persons')
          .orderBy('reportDate', descending: true)
          .get();
      
      _missingPersons = snapshot.docs
          .map((doc) => MissingPerson.fromDocument(doc))
          .toList();
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<String?> uploadImage(File imageFile) async {
    try {
      final String fileName = 'missing_person_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final Reference ref = _storage.ref().child('missing_persons').child(fileName);
      
      final UploadTask uploadTask = ref.putFile(imageFile);
      final TaskSnapshot snapshot = await uploadTask;
      
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      _errorMessage = 'Failed to upload image: $e';
      notifyListeners();
      return null;
    }
  }
  
  Future<bool> reportMissingPerson({
    required String name,
    required int age,
    required String gender,
    required String description,
    required File imageFile,
    required String lastSeenLocation,
    required DateTime lastSeenDate,
    required String reporterName,
    required String reporterPhone,
    required String reporterEmail,
    List<String> tags = const [],
    Map<String, dynamic> additionalInfo = const {},
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // Upload image
      final String? imageUrl = await uploadImage(imageFile);
      if (imageUrl == null) {
        return false;
      }
      
      // Get coordinates for last seen location
      double? latitude, longitude;
      try {
        final locations = await locationFromAddress(lastSeenLocation);
        if (locations.isNotEmpty) {
          latitude = locations.first.latitude;
          longitude = locations.first.longitude;
        }
      } catch (e) {
        print('Failed to get coordinates: $e');
      }
      
      final missingPerson = MissingPerson(
        id: '',
        name: name,
        age: age,
        gender: gender,
        description: description,
        imageUrl: imageUrl,
        lastSeenLocation: lastSeenLocation,
        lastSeenDate: lastSeenDate,
        reporterName: reporterName,
        reporterPhone: reporterPhone,
        reporterEmail: reporterEmail,
        reportDate: DateTime.now(),
        latitude: latitude,
        longitude: longitude,
        tags: tags,
        additionalInfo: additionalInfo,
      );
      
      await _firestore.collection('missing_persons').add(missingPerson.toMap());
      
      // Reload the list
      await loadMissingPersons();
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to report missing person: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> markAsFound(String personId, String foundDetails) async {
    try {
      await _firestore.collection('missing_persons').doc(personId).update({
        'isFound': true,
        'foundDetails': foundDetails,
        'foundDate': FieldValue.serverTimestamp(),
      });
      
      await loadMissingPersons();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to mark as found: $e';
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> sendSOSAlert({
    required String userId,
    required String userName,
    required String userPhone,
    String? message,
    List<String>? emergencyContacts,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // Get current location
      final position = await _getCurrentPosition();
      if (position == null) {
        _errorMessage = 'Failed to get current location';
        _isLoading = false;
        notifyListeners();
        return false;
      }
      
      // Get address from coordinates
      String address = 'Unknown location';
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;
          address = '${placemark.street}, ${placemark.locality}, ${placemark.country}';
        }
      } catch (e) {
        print('Failed to get address: $e');
      }
      
      final sosAlert = SOSAlert(
        id: '',
        userId: userId,
        userName: userName,
        userPhone: userPhone,
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
        timestamp: DateTime.now(),
        message: message,
        emergencyContacts: emergencyContacts ?? [],
      );
      
      await _firestore.collection('sos_alerts').add(sosAlert.toMap());
      
      // Load SOS alerts
      await loadSOSAlerts();
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to send SOS alert: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  Future<Position?> _getCurrentPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }
      
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        return null;
      }
      
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }
  
  Future<void> loadSOSAlerts() async {
    try {
      final snapshot = await _firestore
          .collection('sos_alerts')
          .where('status', isEqualTo: 'active')
          .orderBy('timestamp', descending: true)
          .get();
      
      _sosAlerts = snapshot.docs
          .map((doc) => SOSAlert.fromDocument(doc))
          .toList();
      
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
  
  Future<List<MissingPerson>> searchMissingPersons(String query) async {
    if (query.isEmpty) return _missingPersons;
    
    final lowercaseQuery = query.toLowerCase();
    return _missingPersons.where((person) {
      return person.name.toLowerCase().contains(lowercaseQuery) ||
             person.description.toLowerCase().contains(lowercaseQuery) ||
             person.lastSeenLocation.toLowerCase().contains(lowercaseQuery) ||
             person.tags.any((tag) => tag.toLowerCase().contains(lowercaseQuery));
    }).toList();
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}