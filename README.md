# AmberWave - Missing Person Finder App

AmberWave is a Flutter-based mobile application designed to help find missing persons through community involvement and technology integration. The app provides essential features for reporting missing persons, generating QR codes, creating posters, and emergency SOS alerts.

## Features

### Core Features
1. **SOS Emergency Alert System** - Send location-based emergency alerts with one touch
2. **QR Code Generation** - Create QR codes with missing person information for easy sharing
3. **24-Hour Missing Person Poster Generation** - Generate professional PDF posters for distribution
4. **Missing Person Database** - Comprehensive database with search and filter capabilities

### Key Functionalities
- **User Authentication** - Firebase Auth with email/anonymous login
- **Real-time Database** - Cloud Firestore for data storage
- **Image Storage** - Firebase Storage for photos
- **Location Services** - GPS location for SOS alerts and last seen locations
- **PDF Generation** - Professional missing person posters
- **QR Code Scanner** - Scan QR codes to view missing person details
- **Push Notifications** - Real-time alerts for updates

## Technology Stack

### Frontend
- **Flutter** - Cross-platform mobile development
- **Provider** - State management
- **Flutter ScreenUtil** - Responsive design

### Backend & Services
- **Firebase Core** - Backend infrastructure
- **Cloud Firestore** - NoSQL database
- **Firebase Auth** - Authentication
- **Firebase Storage** - File storage
- **Google Maps** - Location services

### Key Packages
- `qr_flutter` & `qr_code_scanner` - QR code functionality
- `pdf` & `printing` - PDF generation and printing
- `geolocator` & `geocoding` - Location services
- `image_picker` - Photo selection
- `url_launcher` - Emergency calling

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/
│   └── missing_person_model.dart      # Data models
├── providers/
│   ├── auth_provider.dart             # Authentication logic
│   └── missing_person_provider.dart   # Missing person operations
├── screens/
│   ├── splash_screen.dart             # Splash screen
│   ├── auth/
│   │   └── auth_screen.dart           # Login/Register
│   ├── home/
│   │   └── home_screen.dart           # Main dashboard
│   ├── missing_person/
│   │   ├── missing_persons_list_screen.dart
│   │   ├── report_missing_person_screen.dart
│   │   └── missing_person_detail_screen.dart
│   ├── sos/
│   │   └── sos_screen.dart            # Emergency SOS
│   └── profile/
│       └── profile_screen.dart        # User profile
├── services/
│   ├── qr_service.dart               # QR code generation
│   └── poster_service.dart           # PDF poster generation
└── utils/
    └── app_colors.dart               # Color constants
```

## Setup Instructions

### Prerequisites
1. Flutter SDK (>=3.0.0)
2. Firebase Project
3. Google Maps API Key
4. Android Studio / VS Code

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd amberwave
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project at https://console.firebase.google.com
   - Enable Authentication, Firestore, and Storage
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place configuration files in respective platform directories
   - Update `firebase_options.dart` with your project details

4. **Google Maps Setup**
   - Get API key from Google Cloud Console
   - Enable Maps SDK for Android/iOS
   - Add API key to `android/app/src/main/AndroidManifest.xml`

5. **Run the app**
   ```bash
   flutter run
   ```

## Firebase Configuration

### Firestore Collections Structure

#### `missing_persons`
```json
{
  "name": "string",
  "age": "number",
  "gender": "string",
  "description": "string",
  "imageUrl": "string",
  "lastSeenLocation": "string",
  "lastSeenDate": "timestamp",
  "reporterName": "string",
  "reporterPhone": "string",
  "reporterEmail": "string",
  "reportDate": "timestamp",
  "latitude": "number",
  "longitude": "number",
  "tags": "array",
  "isFound": "boolean",
  "additionalInfo": "object"
}
```

#### `sos_alerts`
```json
{
  "userId": "string",
  "userName": "string",
  "userPhone": "string",
  "latitude": "number",
  "longitude": "number",
  "address": "string",
  "timestamp": "timestamp",
  "status": "string",
  "message": "string",
  "emergencyContacts": "array"
}
```

#### `users`
```json
{
  "uid": "string",
  "name": "string",
  "email": "string",
  "phone": "string",
  "emergencyContacts": "array",
  "preferences": "object",
  "createdAt": "timestamp"
}
```

## Permissions Required

### Android Permissions
- `INTERNET` - Network access
- `ACCESS_FINE_LOCATION` - GPS location
- `ACCESS_COARSE_LOCATION` - Network location
- `CAMERA` - Photo capture
- `READ_EXTERNAL_STORAGE` - Photo access
- `WRITE_EXTERNAL_STORAGE` - File saving
- `CALL_PHONE` - Emergency calling

### iOS Permissions
Add to `ios/Runner/Info.plist`:
- `NSCameraUsageDescription`
- `NSPhotoLibraryUsageDescription`
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysUsageDescription`

## Key Features Implementation

### 1. SOS Emergency System
- Long-press activation with haptic feedback
- Automatic location detection
- Emergency contact notification
- Integration with local emergency services

### 2. QR Code Generation
- Embedded missing person information
- Scannable contact details
- Logo integration
- High error correction level

### 3. PDF Poster Generation
- Professional layout design
- High-quality image integration
- Multiple poster formats (full-size and compact)
- Print-ready output

### 4. Search & Filter System
- Text-based search across all fields
- Status filters (Missing/Found/Recent)
- Location-based filtering
- Tag-based categorization

## Customization

### Color Scheme
Modify `lib/utils/app_colors.dart` to change the app's color scheme:
- Primary: Amber (#FFC107)
- Emergency: Red (#E53E3E)
- Success: Green (#38A169)

### Emergency Numbers
Update emergency contact numbers in `lib/screens/sos/sos_screen.dart`:
- Police: 100 (India)
- Ambulance: 108 (India)
- Fire Service: 101 (India)
- Women Helpline: 1091 (India)

## Build Configuration

### Android Build
```bash
flutter build apk --release
# or for app bundle
flutter build appbundle --release
```

### iOS Build
```bash
flutter build ios --release
```

## Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Security Considerations

- All user data is stored securely in Firebase with proper security rules
- Image uploads are validated and resized for security
- Location data is encrypted during transmission
- Emergency contacts are stored with user consent
- Authentication tokens are handled securely by Firebase Auth

## Privacy Policy

- User location is only accessed during SOS emergencies or when reporting missing persons
- Personal information is only shared with relevant authorities
- Users can delete their data at any time
- No data is sold to third parties
- All data handling complies with privacy regulations

## Support & Contact

For technical support or questions:
- Email: support@amberwave.app
- Documentation: https://docs.amberwave.app
- Issues: GitHub Issues page

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Flutter team for the excellent framework
- Firebase for backend services
- Open source contributors
- Missing persons advocacy organizations for guidance

## Roadmap

### Version 2.0 Features
- [ ] AI-powered facial recognition
- [ ] Multi-language support
- [ ] Voice notes for descriptions
- [ ] Integration with law enforcement databases
- [ ] Community volunteer network
- [ ] Advanced analytics dashboard
- [ ] Geofencing alerts
- [ ] Social media integration
- [ ] Offline mode support
- [ ] Advanced search filters

### Version 2.5 Features
- [ ] Machine learning for pattern recognition
- [ ] Chatbot for reporting assistance
- [ ] Video testimonials
- [ ] Timeline tracking
- [ ] Case management system for authorities

## Performance Optimization

### Image Optimization
- Images are automatically compressed to reduce storage costs
- Progressive loading for better user experience
- Cached images for offline viewing

### Database Optimization
- Indexed queries for fast search results
- Pagination for large datasets
- Optimized Firestore rules for security and performance

### App Performance
- Lazy loading of screens
- Efficient state management with Provider
- Minimized build times with proper widget structure

## Troubleshooting

### Common Issues

1. **Firebase connection issues**
   - Verify `google-services.json` is in the correct location
   - Check Firebase project configuration
   - Ensure all required Firebase services are enabled

2. **Location permission denied**
   - Check device location settings
   - Verify app permissions in device settings
   - Ensure location services are enabled

3. **QR code scanning not working**
   - Verify camera permissions
   - Check if QR code is clear and well-lit
   - Try scanning from different angles

4. **PDF generation failing**
   - Check device storage space
   - Verify write permissions
   - Ensure image is properly selected

### Debug Commands
```bash
# Check Flutter doctor for issues
flutter doctor

# Clean and rebuild
flutter clean
flutter pub get
flutter run

# Enable verbose logging
flutter run --verbose

# Check device logs
flutter logs
```

## Deployment

### Google Play Store (Android)
1. Generate signed APK/AAB
2. Create store listing with screenshots
3. Set up app content rating
4. Configure pricing and distribution
5. Submit for review

### Apple App Store (iOS)
1. Archive build in Xcode
2. Upload to App Store Connect
3. Configure app information
4. Submit for App Store review
5. Monitor review status

### Firebase Hosting (Web - Future)
```bash
flutter build web
firebase deploy --only hosting
```

## Monitoring & Analytics

### Firebase Analytics
- Track user engagement
- Monitor app crashes
- Measure feature usage
- A/B test new features

### Performance Monitoring
- Monitor app startup time
- Track network request performance
- Monitor memory usage
- Identify performance bottlenecks

## Backup & Recovery

### Data Backup
- Automatic Firebase backups
- Export functionality for user data
- Regular database snapshots
- Disaster recovery procedures

### Recovery Procedures
- Database restoration steps
- User account recovery
- Image storage recovery
- Contact information backup

---

**Note**: This is a community-driven application designed to help find missing persons. Always contact local authorities and emergency services for urgent situations.