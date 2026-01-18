import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:flutter/services.dart' show TargetPlatform, rootBundle;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../widgets/electrospot_loader.dart';
import 'vehicles_page.dart';
import 'rfid_page.dart';
import 'favourites_page.dart';
import 'support_page.dart';
import 'partner_page.dart';
import 'about_page.dart';
import '../config/theme.dart';

class HomePage extends StatefulWidget {
  final int initialIndex;
  const HomePage({super.key, this.initialIndex = 0});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _selectedIndex;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  final List<Widget> _pages = [
    const HomeContent(),
    const MapViewContent(),
    const BookingsContent(),
    const ProfileContent(),
    const NotificationsContent(),
  ];

  bool get _isDesktopOrWeb {
    return kIsWeb || MediaQuery.of(context).size.width > 800;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktopOrWeb;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Image.asset('assets/images/logoes.png', width: 32, height: 32),
            const SizedBox(width: 12),
            const Text(
              'ElectroSpot',
              style: TextStyle(
                fontFamily: 'Groote',
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
        actions: [
          // Desktop/Web navigation in top bar
          if (isDesktop) ...[
            TextButton.icon(
              onPressed: () => setState(() => _selectedIndex = 0),
              icon: Icon(
                _selectedIndex == 0 ? Icons.home : Icons.home_outlined,
                color: Colors.white,
              ),
              label: const Text('Home', style: TextStyle(color: Colors.white)),
              style: TextButton.styleFrom(
                backgroundColor: _selectedIndex == 0
                    ? Colors.white.withOpacity(0.2)
                    : Colors.transparent,
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _selectedIndex = 1),
              icon: Icon(
                _selectedIndex == 1 ? Icons.map : Icons.map_outlined,
                color: Colors.white,
              ),
              label: const Text('Map', style: TextStyle(color: Colors.white)),
              style: TextButton.styleFrom(
                backgroundColor: _selectedIndex == 1
                    ? Colors.white.withOpacity(0.2)
                    : Colors.transparent,
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _selectedIndex = 2),
              icon: Icon(
                _selectedIndex == 2
                    ? Icons.calendar_today
                    : Icons.calendar_today_outlined,
                color: Colors.white,
              ),
              label: const Text(
                'Bookings',
                style: TextStyle(color: Colors.white),
              ),
              style: TextButton.styleFrom(
                backgroundColor: _selectedIndex == 2
                    ? Colors.white.withOpacity(0.2)
                    : Colors.transparent,
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _selectedIndex = 3),
              icon: Icon(
                _selectedIndex == 3 ? Icons.person : Icons.person_outline,
                color: Colors.white,
              ),
              label: const Text(
                'Profile',
                style: TextStyle(color: Colors.white),
              ),
              style: TextButton.styleFrom(
                backgroundColor: _selectedIndex == 3
                    ? Colors.white.withOpacity(0.2)
                    : Colors.transparent,
              ),
            ),
            const SizedBox(width: 16),
          ],
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _pages[_selectedIndex],
      floatingActionButton: isDesktop
          ? null
          : SizedBox(
              width: 70,
              height: 70,
              child: FloatingActionButton(
                onPressed: () {
                  setState(() {
                    _selectedIndex = 1; // Map page
                  });
                },
                backgroundColor: AppColors.primary,
                elevation: 8,
                shape: const CircleBorder(),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Image.asset(
                    'assets/images/logoes.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: isDesktop
          ? null
          : BottomAppBar(
              shape: const CircularNotchedRectangle(),
              notchMargin: 10,
              child: SizedBox(
                height: 60,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(Icons.home_outlined, Icons.home, 'Home', 0),
                    _buildNavItem(
                      Icons.calendar_today_outlined,
                      Icons.calendar_today,
                      'Bookings',
                      2,
                    ),
                    const SizedBox(width: 40), // Space for FAB
                    _buildNavItem(
                      Icons.person_outline,
                      Icons.person,
                      'Profile',
                      3,
                    ),
                    _buildMoreItem(),
                  ],
                ),
              ),
            ),
      endDrawer: Drawer(
        child: Column(
          children: [
            // Blue Header with Logo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: const BoxDecoration(color: AppColors.primary),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logoes.png',
                    width: 80,
                    height: 80,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'ElectroSpot',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontFamily: 'Groote',
                    ),
                  ),
                ],
              ),
            ),
            // User Profile Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: AppColors.primaryDark),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 35,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'John Doe',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '+1234567890',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                ],
              ),
            ),
            // Drawer Menu Items
            Expanded(
              child: Container(
                color: Colors.white,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _buildDrawerItem(
                      icon: Icons.directions_car_outlined,
                      title: 'My Vehicles',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const VehiclesPage(),
                          ),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.credit_card,
                      title: 'RFID',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RfidPage(),
                          ),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.favorite_border,
                      title: 'Favourites',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FavouritesPage(),
                          ),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.headset_mic_outlined,
                      title: 'Support',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SupportPage(),
                          ),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.handshake_outlined,
                      title: 'Partner with us',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PartnerPage(),
                          ),
                        );
                      },
                    ),
                    _buildDrawerItem(
                      icon: Icons.info_outline,
                      title: 'About Us',
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AboutPage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Version Footer
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Text(
                'Version: 1.0.0',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey.shade700),
      title: Text(
        title,
        style: TextStyle(color: color ?? Colors.black, fontSize: 16),
      ),
      onTap: onTap,
    );
  }

  Widget _buildNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index,
  ) {
    final isSelected = _selectedIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? AppColors.primary : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? AppColors.primary : Colors.grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreItem() {
    return Expanded(
      child: InkWell(
        onTap: () {
          _scaffoldKey.currentState?.openEndDrawer();
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu, color: Colors.grey, size: 24),
            const SizedBox(height: 4),
            Text(
              'More',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Home Content
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Banner
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Find the nearest charging station',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),

          // Nearby Stations
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Nearby Stations',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                TextButton(onPressed: () {}, child: const Text('See All')),
              ],
            ),
          ),

          // Empty State
          Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.ev_station, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'No Stations Found',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Check the map to find charging stations near you',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Map View Content
class MapViewContent extends StatefulWidget {
  const MapViewContent({super.key});

  @override
  State<MapViewContent> createState() => _MapViewContentState();
}

class _MapViewContentState extends State<MapViewContent> {
  GoogleMapController? mapController;
  bool _locationPermissionGranted = false;
  LatLng? _currentLocation;
  bool _isLoadingLocation = true;
  Set<Marker> _markers = {};

  // Custom marker icons
  BitmapDescriptor? greenMarker;
  BitmapDescriptor? orangeMarker;
  BitmapDescriptor? redMarker;

  // Default center (India)
  final LatLng _defaultCenter = const LatLng(20.5937, 78.9629); // India center

  @override
  void initState() {
    super.initState();
    _loadCustomMarkers();
    _requestLocationPermission();
    _loadStationsFromAPI();
  }

  Future<void> _loadStationsFromAPI() async {
    // Don't load stations here - wait for markers to load first
    // Stations will be loaded after markers are ready in _loadCustomMarkers
  }

  Future<void> _loadCustomMarkers() async {
    // Load custom PNG markers with larger size for better visibility
    // Use platform-specific size: larger for Android, standard for others
    final markerSize = defaultTargetPlatform == TargetPlatform.android
        ? 150.0 // Bigger on Android
        : 90.0; // Standard size for other platforms

    greenMarker = await _createScaledMarker(
      'assets/images/green.png',
      markerSize,
    );

    orangeMarker = await _createScaledMarker(
      'assets/images/orange.png',
      markerSize,
    );

    redMarker = await _createScaledMarker('assets/images/red.png', markerSize);

    // Reload stations after markers are loaded
    await _createNearbyStations();
  }

  Future<BitmapDescriptor> _createScaledMarker(
    String assetPath,
    double targetSize,
  ) async {
    // Load the image
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();

    // Decode the image
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    final ui.Image image = frameInfo.image;

    // Calculate scale factor to reach target size
    final double scale = targetSize / image.width;
    final int newWidth = (image.width * scale).toInt();
    final int newHeight = (image.height * scale).toInt();

    // Create a new scaled image
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Rect.fromLTWH(0, 0, newWidth.toDouble(), newHeight.toDouble()),
      Paint(),
    );
    final ui.Picture picture = pictureRecorder.endRecording();
    final ui.Image scaledImage = await picture.toImage(newWidth, newHeight);

    // Convert scaled image to bytes
    final ByteData? byteData = await scaledImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final Uint8List scaledBytes = byteData!.buffer.asUint8List();

    // Create BitmapDescriptor from scaled bytes
    return BitmapDescriptor.fromBytes(scaledBytes);
  }

  Future<void> _requestLocationPermission() async {
    if (kIsWeb) {
      // On web, directly try to get location (browser handles permissions)
      await _getCurrentLocation();
      setState(() {
        _locationPermissionGranted = _currentLocation != null;
        _isLoadingLocation = false;
      });

      if (_currentLocation == null) {
        _showWebLocationErrorDialog();
      }
    } else {
      // Mobile/Desktop: use permission_handler
      final status = await Permission.location.request();

      if (status.isGranted) {
        await _getCurrentLocation();
        setState(() {
          _locationPermissionGranted = true;
          _isLoadingLocation = false;
        });
      } else {
        setState(() {
          _isLoadingLocation = false;
        });
        if (status.isDenied) {
          _showPermissionDeniedDialog();
        } else if (status.isPermanentlyDenied) {
          _showPermissionPermanentlyDeniedDialog();
        }
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      // Get current position with timeout for web
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
      });

      // Reload stations with user location marker
      await _createNearbyStations();

      // Move camera to user location
      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: _currentLocation!, zoom: 12.0, tilt: 0),
          ),
        );
      }
    } catch (e) {
      // Location error handled silently
    }
  }

  Future<void> _createNearbyStations() async {
    // Initialize markers with user location (blue marker)
    _markers = {};

    if (_currentLocation != null) {
      // Add blue marker for user's current location
      // Using 210.0 for a vibrant blue color (between cyan and pure blue)
      final blueIcon = BitmapDescriptor.defaultMarkerWithHue(210.0);
      _markers.add(
        Marker(
          markerId: const MarkerId('my_location'),
          position: _currentLocation!,
          icon: blueIcon,
          infoWindow: const InfoWindow(
            title: 'My Location',
            snippet: 'You are here',
          ),
        ),
      );
    }

    // Add GOEC Charging Station marker
    final goecStation = LatLng(10.0897839, 76.4977447);
    _markers.add(
      Marker(
        markerId: const MarkerId('goec_station'),
        position: goecStation,
        icon:
            greenMarker ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'GOEC Charging Station',
          snippet: 'CCS2 • ₹15/kWh • Available',
        ),
        onTap: () => _showStationDetails(
          context,
          'GOEC Charging Station',
          goecStation,
          'CCS2',
          '₹15/kWh',
          'Available',
        ),
      ),
    );

    // Add KSEB Charging Station marker
    final ksebStation = LatLng(10.0158786, 76.5652414);
    _markers.add(
      Marker(
        markerId: const MarkerId('kseb_station'),
        position: ksebStation,
        icon:
            greenMarker ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'KSEB Charging Station',
          snippet: 'Type 2 • ₹12/kWh • Available',
        ),
        onTap: () => _showStationDetails(
          context,
          'KSEB Charging Station',
          ksebStation,
          'Type 2',
          '₹12/kWh',
          'Available',
        ),
      ),
    );

    setState(() {});
  }

  void _showStationDetails(
    BuildContext context,
    String stationName,
    LatLng position,
    String chargerType,
    String price,
    String availability,
  ) {
    showDialog(
      context: context,
      builder: (context) => _StationDialog(
        stationName: stationName,
        position: position,
        defaultChargerType: chargerType,
        availability: availability,
      ),
    );
  }

  Future<void> _launchGoogleMaps(LatLng destination) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${destination.latitude},${destination.longitude}',
    );

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open Google Maps'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening maps: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _moveToCurrentLocation() async {
    if (_currentLocation != null && mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: _currentLocation!,
            zoom: 18.0, // Higher zoom for exact location view
            tilt: 45.0, // Slight tilt for better perspective
          ),
        ),
      );
    } else {
      await _getCurrentLocation();
      if (_currentLocation != null && mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: _currentLocation!,
              zoom: 18.0, // Higher zoom for exact location view
              tilt: 45.0, // Slight tilt for better perspective
            ),
          ),
        );
      }
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'ElectroSpot needs access to your location to show nearby charging stations.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _requestLocationPermission();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Grant Permission'),
          ),
        ],
      ),
    );
  }

  void _showPermissionPermanentlyDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'Location permission is permanently denied. Please enable it in app settings to use this feature.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showWebLocationErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Access Required'),
        content: const Text(
          'To show your location:\n\n'
          '1. Click the 🔒 icon in your browser\'s address bar\n'
          '2. Allow location access for this site\n'
          '3. Refresh the page\n\n'
          'Note: Location only works on HTTPS or localhost in Chrome.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _requestLocationPermission();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    // Move to current location if permission already granted
    if (_locationPermissionGranted) {
      _moveToCurrentLocation();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingLocation) {
      return const ElectroSpotLoadingScreen(
        message: 'Getting your location...',
        isFullScreen: true,
      );
    }

    return Stack(
      children: [
        GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: CameraPosition(
            target: _currentLocation ?? _defaultCenter,
            zoom: _currentLocation != null
                ? 18.0
                : 15.0, // Higher zoom when location found
            tilt: _currentLocation != null ? 45.0 : 0.0,
          ),
          markers: _markers,
          myLocationEnabled: false, // Using custom blue marker instead
          myLocationButtonEnabled: false,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
        ),
        // Search bar overlay
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search for charging stations...',
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.grey.shade600),
              ),
            ),
          ),
        ),
        // My Location button
        if (_locationPermissionGranted)
          Positioned(
            bottom: MediaQuery.of(context).size.width > 800 ? 40 : 160,
            right: 16,
            child: FloatingActionButton(
              onPressed: _moveToCurrentLocation,
              backgroundColor: Colors.white,
              heroTag: 'location',
              child: const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),
        // Filter button
        Positioned(
          bottom: MediaQuery.of(context).size.width > 800 ? 100 : 90,
          right: 16,
          child: FloatingActionButton(
            onPressed: () {
              _showFilterBottomSheet(context);
            },
            backgroundColor: Colors.white,
            heroTag: 'filter',
            child: const Icon(Icons.filter_list, color: AppColors.primary),
          ),
        ),
      ],
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Stations',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(
                  Icons.electrical_services,
                  color: AppColors.primary,
                ),
                title: const Text('Available Only'),
                trailing: Switch(
                  value: false,
                  onChanged: (value) {},
                  activeThumbColor: AppColors.primary,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.speed, color: AppColors.primary),
                title: const Text('Fast Charging'),
                trailing: Switch(
                  value: false,
                  onChanged: (value) {},
                  activeThumbColor: AppColors.primary,
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.location_on,
                  color: AppColors.primary,
                ),
                title: const Text('Within 5 km'),
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                  activeThumbColor: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Apply Filters',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Bookings Content
class BookingsContent extends StatelessWidget {
  const BookingsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Your Bookings',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No bookings yet',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}

// Notifications Content
class NotificationsContent extends StatelessWidget {
  const NotificationsContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Notifications',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No new notifications',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}

// Profile Content
class ProfileContent extends StatelessWidget {
  const ProfileContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: const Icon(Icons.person, size: 50, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          const Text(
            'John Doe',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'john.doe@example.com',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 32),
          _buildMenuItem(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.history,
            title: 'Charging History',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.payment,
            title: 'Payment Methods',
            onTap: () {},
          ),
          _buildMenuItem(icon: Icons.settings, title: 'Settings', onTap: () {}),
          _buildMenuItem(
            icon: Icons.help_outline,
            title: 'Help & Support',
            onTap: () {},
          ),
          _buildMenuItem(
            icon: Icons.logout,
            title: 'Logout',
            onTap: () {},
            color: Colors.red,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey.shade700),
      title: Text(
        title,
        style: TextStyle(color: color ?? Colors.black, fontSize: 16),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey.shade400,
      ),
      onTap: onTap,
    );
  }
}

// Station Dialog with dropdown
class _StationDialog extends StatefulWidget {
  final String stationName;
  final LatLng position;
  final String defaultChargerType;
  final String availability;

  const _StationDialog({
    required this.stationName,
    required this.position,
    required this.defaultChargerType,
    required this.availability,
  });

  @override
  State<_StationDialog> createState() => _StationDialogState();
}

class _StationDialogState extends State<_StationDialog> {
  String? _selectedChargerType;
  String? _price;

  // Define available charger types and their prices
  final Map<String, String> _chargerPrices = {
    'CCS2': '₹15/kWh',
    'Type 2': '₹12/kWh',
    'CHAdeMO': '₹18/kWh',
    'Bharat AC': '₹10/kWh',
    'Bharat DC': '₹14/kWh',
  };

  // Station amenities and features
  List<Map<String, dynamic>> get _amenities {
    if (widget.stationName.contains('GOEC')) {
      return [
        {'icon': Icons.local_parking, 'name': 'Parking'},
        {'icon': Icons.restaurant, 'name': 'Restaurant Nearby'},
        {'icon': Icons.wifi, 'name': 'Free WiFi'},
        {'icon': Icons.coffee, 'name': 'Coffee Shop'},
        {'icon': Icons.security, 'name': '24/7 Security'},
      ];
    } else {
      return [
        {'icon': Icons.local_parking, 'name': 'Parking'},
        {'icon': Icons.wifi, 'name': 'Free WiFi'},
        {'icon': Icons.store, 'name': 'Shopping Mall'},
        {'icon': Icons.wc, 'name': 'Restrooms'},
        {'icon': Icons.accessibility, 'name': 'Wheelchair Access'},
      ];
    }
  }

  List<Map<String, dynamic>> get _features {
    if (widget.stationName.contains('GOEC')) {
      return [
        {'icon': Icons.speed, 'name': 'Fast Charging', 'desc': 'Up to 50kW'},
        {'icon': Icons.schedule, 'name': 'Quick Charge', 'desc': '30 min'},
        {'icon': Icons.payment, 'name': 'Multiple Payment', 'desc': 'QR, Card'},
      ];
    } else {
      return [
        {
          'icon': Icons.speed,
          'name': 'Standard Charging',
          'desc': 'Up to 22kW',
        },
        {'icon': Icons.schedule, 'name': 'Full Charge', 'desc': '2-3 hours'},
        {'icon': Icons.payment, 'name': 'Easy Payment', 'desc': 'QR, UPI'},
      ];
    }
  }

  @override
  void initState() {
    super.initState();
    _selectedChargerType = widget.defaultChargerType;
    _price = _chargerPrices[widget.defaultChargerType];
  }

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380, maxHeight: 650),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Simple Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.ev_station,
                            color: AppColors.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.stationName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: widget.availability == 'Available'
                                  ? Colors.green.shade50
                                  : Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: widget.availability == 'Available'
                                    ? Colors.green.shade300
                                    : Colors.orange.shade300,
                              ),
                            ),
                            child: Text(
                              widget.availability == 'Available'
                                  ? 'Available'
                                  : 'Busy',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: widget.availability == 'Available'
                                    ? Colors.green.shade700
                                    : Colors.orange.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Charger Type
                        Text(
                          'Charger Type',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedChargerType,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.shade200,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                          ),
                          items: _chargerPrices.keys.map((String charger) {
                            return DropdownMenuItem<String>(
                              value: charger,
                              child: Text(
                                charger,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _selectedChargerType = newValue;
                                _price = _chargerPrices[newValue];
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 20),

                        // Price
                        if (_price != null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.currency_rupee,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _price!,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 20),

                        // Features & Amenities
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Features
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _features.map((feature) {
                                return Chip(
                                  label: Text(
                                    '${feature['name'] as String} • ${feature['desc'] as String}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  avatar: Icon(
                                    feature['icon'] as IconData,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  backgroundColor: Colors.green.shade50,
                                  labelStyle: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  side: BorderSide.none,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.standard,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 8),
                            // Amenities
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _amenities.map((amenity) {
                                return Chip(
                                  label: Text(
                                    amenity['name'] as String,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  avatar: Icon(
                                    amenity['icon'] as IconData,
                                    size: 18,
                                    color: Colors.grey.shade600,
                                  ),
                                  backgroundColor: Colors.grey.shade50,
                                  labelStyle: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  side: BorderSide.none,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.standard,
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Action Button
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        final state = context
                            .findAncestorStateOfType<_MapViewContentState>();
                        state?._launchGoogleMaps(widget.position);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Get Directions',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
