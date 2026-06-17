import 'package:location/location.dart' as loc;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

class FindCareScreen extends StatefulWidget {
  const FindCareScreen({super.key});

  @override
  State<FindCareScreen> createState() => _FindCareScreenState();
}

class _FindCareScreenState extends State<FindCareScreen>
    with SingleTickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();
  final MapController _mapController = MapController();
  late TabController _tabController;

  // Default location — Pune, Maharashtra
  LatLng _currentLocation = const LatLng(18.5204, 73.8567);
  bool _locationLoaded = false;
  Map<String, dynamic>? _selectedHospital;

  // Sample hospitals near Pune
  // In production these would come from an API
  final List<Map<String, dynamic>> _hospitals = [
    {
      'name': 'Ruby Hall Clinic',
      'address': 'Sassoon Road, Pune, Maharashtra 411001',
      'phone': '+91 20 6645 5555',
      'type': 'Multi Specialty Hospital',
      'lat': 18.5314,
      'lng': 73.8746,
      'rating': 4.5,
    },
    {
      'name': 'KEM Hospital Pune',
      'address': 'Rasta Peth, Pune, Maharashtra 411011',
      'phone': '+91 20 2612 6300',
      'type': 'Government Hospital',
      'lat': 18.5155,
      'lng': 73.8666,
      'rating': 4.2,
    },
    {
      'name': 'Jehangir Hospital',
      'address': '32 Sassoon Road, Pune, Maharashtra 411001',
      'phone': '+91 20 6681 5000',
      'type': 'Multi Specialty Hospital',
      'lat': 18.5289,
      'lng': 73.8756,
      'rating': 4.4,
    },
    {
      'name': 'Deenanath Mangeshkar Hospital',
      'address': 'Erandwane, Pune, Maharashtra 411004',
      'phone': '+91 20 4015 1000',
      'type': 'Multi Specialty Hospital',
      'lat': 18.5089,
      'lng': 73.8316,
      'rating': 4.6,
    },
    {
      'name': 'Pune Institute of Mental Health',
      'address': 'Yerwada, Pune, Maharashtra 411006',
      'phone': '+91 20 2668 0200',
      'type': 'Mental Health Clinic',
      'lat': 18.5537,
      'lng': 73.9028,
      'rating': 4.3,
    },
    {
      'name': 'iCall Pune Counselling',
      'address': 'FC Road, Pune, Maharashtra 411004',
      'phone': '+91 9152987821',
      'type': 'Mental Health Clinic',
      'lat': 18.5195,
      'lng': 73.8384,
      'rating': 4.4,
    },
    {
      'name': 'Aditya Birla Memorial Hospital',
      'address': 'Chinchwad, Pune, Maharashtra 411033',
      'phone': '+91 20 3071 7171',
      'type': 'Multi Specialty Hospital',
      'lat': 18.6298,
      'lng': 73.7997,
      'rating': 4.3,
    },
    {
      'name': 'Sahyadri Hospital',
      'address': 'Deccan Gymkhana, Pune, Maharashtra 411004',
      'phone': '+91 20 6721 0000',
      'type': 'Multi Specialty Hospital',
      'lat': 18.5156,
      'lng': 73.8397,
      'rating': 4.4,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _requestLocation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _requestLocation() async {
    final location = loc.Location();

    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        setState(() {
          _currentLocation = const LatLng(18.5204, 73.8567);
          _locationLoaded = true;
        });
        return;
      }
    }

    loc.PermissionStatus permission = await location.hasPermission();
    if (permission == loc.PermissionStatus.denied) {
      permission = await location.requestPermission();
      if (permission != loc.PermissionStatus.granted) {
        setState(() {
          _currentLocation = const LatLng(18.5204, 73.8567);
          _locationLoaded = true;
        });
        return;
      }
    }

    try {
      final locationData = await location.getLocation();
      setState(() {
        _currentLocation = LatLng(
          locationData.latitude ?? 18.5204,
          locationData.longitude ?? 73.8567,
        );
        _locationLoaded = true;
      });
      _mapController.move(_currentLocation, 14);
    } catch (e) {
      setState(() {
        _currentLocation = const LatLng(18.5204, 73.8567);
        _locationLoaded = true;
      });
    }
  }

  void _openInMaps(Map<String, dynamic> hospital) async {
    final lat = hospital['lat'];
    final lng = hospital['lng'];
    final url = Uri.parse(
      'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng&zoom=16',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _callHospital(String phone) async {
    final url = Uri.parse('tel:$phone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  void _showHospitalDetails(Map<String, dynamic> hospital) {
    setState(() => _selectedHospital = hospital);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildHospitalBottomSheet(hospital),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Find Care',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryColor,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.4),
          labelStyle: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          tabs: const [
            Tab(icon: Icon(Icons.map_rounded, size: 18), text: 'Map'),
            Tab(icon: Icon(Icons.list_rounded, size: 18), text: 'List'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMapView(),
          _buildListView(),
        ],
      ),
    );
  }

  // ── Map View ──────────────────────────────────────────────

  Widget _buildMapView() {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentLocation,
            initialZoom: 13.0,
            minZoom: 5,
            maxZoom: 18,
          ),
          children: [
            // OpenStreetMap tile layer
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.mindpulse',
            ),

            // Hospital markers
            MarkerLayer(
              markers: [
                // User location marker
                if (_locationLoaded)
                  Marker(
                    point: _currentLocation,
                    width: 40,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.primaryColor,
                        border: Border.all(
                          color: Colors.white,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryColor.withOpacity(0.4),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_pin_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),

                // Hospital markers
                ..._hospitals.map((hospital) => Marker(
                      point: LatLng(hospital['lat'], hospital['lng']),
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () => _showHospitalDetails(hospital),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hospital['type'] == 'Mental Health Clinic'
                                ? AppTheme.secondaryColor
                                : AppTheme.dangerColor,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.local_hospital_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    )),
              ],
            ),
          ],
        ),

        // Map legend
        Positioned(
          top: 12,
          right: 12,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.cardColor.withOpacity(0.95),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegendItem(
                  color: AppTheme.dangerColor,
                  label: 'Hospital',
                ),
                const SizedBox(height: 6),
                _buildLegendItem(
                  color: AppTheme.secondaryColor,
                  label: 'Mental Health',
                ),
                const SizedBox(height: 6),
                _buildLegendItem(
                  color: AppTheme.primaryColor,
                  label: 'You',
                ),
              ],
            ),
          ),
        ),

        // My location button
        Positioned(
          bottom: 16,
          right: 16,
          child: GestureDetector(
            onTap: () {
              _mapController.move(_currentLocation, 14);
            },
            child: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.my_location_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),

        // Tap hint
        Positioned(
          bottom: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: AppTheme.cardColor.withOpacity(0.9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Tap a marker for details',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.6),
                fontSize: 11,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  // ── List View ─────────────────────────────────────────────

  Widget _buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _hospitals.length,
      itemBuilder: (context, index) {
        final hospital = _hospitals[index];
        final isMental = hospital['type'] == 'Mental Health Clinic';
        final color = isMental ? AppTheme.secondaryColor : AppTheme.dangerColor;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.local_hospital_rounded,
                        color: color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hospital['name'],
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              hospital['type'],
                              style: GoogleFonts.poppins(
                                color: color,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                color: Colors.white.withOpacity(0.4),
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  hospital['address'],
                                  style: GoogleFonts.poppins(
                                    color: Colors.white.withOpacity(0.5),
                                    fontSize: 11,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.star_rounded,
                                color: const Color(0xFFFFD700),
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${hospital['rating']}',
                                style: GoogleFonts.poppins(
                                  color: Colors.white.withOpacity(0.6),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Action buttons
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withOpacity(0.06),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _callHospital(hospital['phone']),
                        icon: Icon(
                          Icons.call_rounded,
                          size: 15,
                          color: AppTheme.positiveColor,
                        ),
                        label: Text(
                          'Call',
                          style: GoogleFonts.poppins(
                            color: AppTheme.positiveColor,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.white.withOpacity(0.06),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _openInMaps(hospital),
                        icon: Icon(
                          Icons.map_rounded,
                          size: 15,
                          color: AppTheme.secondaryColor,
                        ),
                        label: Text(
                          'Directions',
                          style: GoogleFonts.poppins(
                            color: AppTheme.secondaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.white.withOpacity(0.06),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _showAppointmentForm(hospital),
                        icon: Icon(
                          Icons.calendar_today_rounded,
                          size: 15,
                          color: AppTheme.primaryColor,
                        ),
                        label: Text(
                          'Book',
                          style: GoogleFonts.poppins(
                            color: AppTheme.primaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Hospital Bottom Sheet ─────────────────────────────────

  Widget _buildHospitalBottomSheet(Map<String, dynamic> hospital) {
    final isMental = hospital['type'] == 'Mental Health Clinic';
    final color = isMental ? AppTheme.secondaryColor : AppTheme.dangerColor;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.local_hospital_rounded,
                  color: color,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital['name'],
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      hospital['type'],
                      style: GoogleFonts.poppins(
                        color: color,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            icon: Icons.location_on_rounded,
            label: hospital['address'],
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            icon: Icons.phone_rounded,
            label: hospital['phone'],
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            icon: Icons.star_rounded,
            label: 'Rating: ${hospital['rating']} / 5.0',
            color: const Color(0xFFFFD700),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _callHospital(hospital['phone']);
                  },
                  icon: const Icon(Icons.call_rounded, size: 16),
                  label: Text(
                    'Call Now',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.positiveColor,
                    side: BorderSide(
                      color: AppTheme.positiveColor.withOpacity(0.5),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showAppointmentForm(hospital);
                  },
                  icon: const Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                  ),
                  label: Text(
                    'Book Appointment',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    Color? color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: color ?? Colors.white.withOpacity(0.4),
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  // ── Appointment Form ──────────────────────────────────────

  void _showAppointmentForm(Map<String, dynamic> hospital) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final reasonController = TextEditingController();
    String selectedDate = '';
    String selectedTime = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Book Appointment',
                  style: GoogleFonts.raleway(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hospital['name'],
                  style: GoogleFonts.poppins(
                    color: AppTheme.primaryColor,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 20),

                _buildFormField(
                  controller: nameController,
                  label: 'Your Full Name',
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 14),
                _buildFormField(
                  controller: phoneController,
                  label: 'Phone Number',
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                _buildFormField(
                  controller: reasonController,
                  label: 'Reason for Visit',
                  icon: Icons.medical_services_outlined,
                  maxLines: 2,
                ),

                const SizedBox(height: 14),

                // Date picker
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(
                        const Duration(days: 1),
                      ),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(
                        const Duration(days: 30),
                      ),
                      builder: (context, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: ColorScheme.dark(
                            primary: AppTheme.primaryColor,
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) {
                      setModalState(() {
                        selectedDate =
                            '${picked.day}/${picked.month}/${picked.year}';
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          color: AppTheme.primaryColor,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          selectedDate.isEmpty ? 'Select Date' : selectedDate,
                          style: GoogleFonts.poppins(
                            color: selectedDate.isEmpty
                                ? Colors.white.withOpacity(0.3)
                                : Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Time slots
                Text(
                  'Select Time Slot',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    '9:00 AM',
                    '10:00 AM',
                    '11:00 AM',
                    '2:00 PM',
                    '3:00 PM',
                    '4:00 PM',
                  ].map((time) {
                    final isSelected = selectedTime == time;
                    return GestureDetector(
                      onTap: () => setModalState(
                        () => selectedTime = time,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryColor
                                : Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: Text(
                          time,
                          style: GoogleFonts.poppins(
                            color: isSelected
                                ? Colors.white
                                : Colors.white.withOpacity(0.6),
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameController.text.isEmpty ||
                          phoneController.text.isEmpty ||
                          selectedDate.isEmpty ||
                          selectedTime.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please fill all required fields',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: AppTheme.dangerColor,
                          ),
                        );
                        return;
                      }

                      await _firestoreService.saveAppointment(
                        hospitalName: hospital['name'],
                        hospitalAddress: hospital['address'],
                        patientName: nameController.text,
                        patientPhone: phoneController.text,
                        appointmentDate: selectedDate,
                        appointmentTime: selectedTime,
                        reason: reasonController.text,
                      );

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Appointment booked successfully!',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: AppTheme.positiveColor,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Confirm Appointment',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  'Appointment details will be saved to your profile',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          color: Colors.white.withOpacity(0.4),
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 18),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppTheme.primaryColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
