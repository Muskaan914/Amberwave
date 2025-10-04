import 'package:cloud_firestore/cloud_firestore.dart';

class MissingPerson {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String description;
  final String imageUrl;
  final String lastSeenLocation;
  final DateTime lastSeenDate;
  final String reporterName;
  final String reporterPhone;
  final String reporterEmail;
  final DateTime reportDate;
  final double? latitude;
  final double? longitude;
  final List<String> tags;
  final bool isFound;
  final String? foundDetails;
  final DateTime? foundDate;
  final Map<String, dynamic> additionalInfo;

  MissingPerson({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.description,
    required this.imageUrl,
    required this.lastSeenLocation,
    required this.lastSeenDate,
    required this.reporterName,
    required this.reporterPhone,
    required this.reporterEmail,
    required this.reportDate,
    this.latitude,
    this.longitude,
    this.tags = const [],
    this.isFound = false,
    this.foundDetails,
    this.foundDate,
    this.additionalInfo = const {},
  });

  factory MissingPerson.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MissingPerson(
      id: doc.id,
      name: data['name'] ?? '',
      age: data['age'] ?? 0,
      gender: data['gender'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      lastSeenLocation: data['lastSeenLocation'] ?? '',
      lastSeenDate: (data['lastSeenDate'] as Timestamp).toDate(),
      reporterName: data['reporterName'] ?? '',
      reporterPhone: data['reporterPhone'] ?? '',
      reporterEmail: data['reporterEmail'] ?? '',
      reportDate: (data['reportDate'] as Timestamp).toDate(),
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      tags: List<String>.from(data['tags'] ?? []),
      isFound: data['isFound'] ?? false,
      foundDetails: data['foundDetails'],
      foundDate: data['foundDate'] != null 
          ? (data['foundDate'] as Timestamp).toDate() 
          : null,
      additionalInfo: Map<String, dynamic>.from(data['additionalInfo'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'description': description,
      'imageUrl': imageUrl,
      'lastSeenLocation': lastSeenLocation,
      'lastSeenDate': Timestamp.fromDate(lastSeenDate),
      'reporterName': reporterName,
      'reporterPhone': reporterPhone,
      'reporterEmail': reporterEmail,
      'reportDate': Timestamp.fromDate(reportDate),
      'latitude': latitude,
      'longitude': longitude,
      'tags': tags,
      'isFound': isFound,
      'foundDetails': foundDetails,
      'foundDate': foundDate != null ? Timestamp.fromDate(foundDate!) : null,
      'additionalInfo': additionalInfo,
    };
  }

  String getQRCodeData() {
    return '''
Name: $name
Age: $age
Gender: $gender
Last Seen: $lastSeenLocation
Date: ${lastSeenDate.toString().split(' ')[0]}
Contact: $reporterPhone
Email: $reporterEmail
Description: $description
ID: $id
''';
  }
}

class SOSAlert {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final double latitude;
  final double longitude;
  final String address;
  final DateTime timestamp;
  final String status;
  final String? message;
  final List<String> emergencyContacts;

  SOSAlert({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.timestamp,
    this.status = 'active',
    this.message,
    this.emergencyContacts = const [],
  });

  factory SOSAlert.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SOSAlert(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userPhone: data['userPhone'] ?? '',
      latitude: data['latitude']?.toDouble() ?? 0.0,
      longitude: data['longitude']?.toDouble() ?? 0.0,
      address: data['address'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      status: data['status'] ?? 'active',
      message: data['message'],
      emergencyContacts: List<String>.from(data['emergencyContacts'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'timestamp': Timestamp.fromDate(timestamp),
      'status': status,
      'message': message,
      'emergencyContacts': emergencyContacts,
    };
  }
}