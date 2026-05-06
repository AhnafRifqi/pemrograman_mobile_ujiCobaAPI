import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  // ⚠️ GANTI dengan API key kamu dari openweathermap.org (gratis)
  final String apiKey = '7e12b534d44fd39c7db24aea06af0da2';

  final cityController = TextEditingController();
  Map<String, dynamic>? weatherData;
  bool isLoading = false;
  String? errorMessage;

  // Kota default saat pertama buka
  @override
  void initState() {
    super.initState();
    fetchWeather('Jakarta');
  }

  @override
  void dispose() {
    cityController.dispose();
    super.dispose();
  }

  // Fetch data cuaca dari OpenWeatherMap
  Future<void> fetchWeather(String city) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
        '?q=$city&appid=$apiKey&units=metric&lang=id',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          weatherData = json.decode(response.body);
          isLoading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          errorMessage = 'Kota "$city" tidak ditemukan';
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Gagal mengambil data cuaca';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Tidak ada koneksi internet';
        isLoading = false;
      });
    }
  }

  // Logout
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    // StreamBuilder di main.dart otomatis redirect ke LoginPage
  }

  // Pilih icon berdasarkan kondisi cuaca
  IconData getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return Icons.wb_sunny_rounded;
      case 'clouds':
        return Icons.cloud_rounded;
      case 'rain':
      case 'drizzle':
        return Icons.umbrella_rounded;
      case 'thunderstorm':
        return Icons.bolt_rounded;
      case 'snow':
        return Icons.ac_unit_rounded;
      case 'mist':
      case 'fog':
      case 'haze':
        return Icons.blur_on_rounded;
      default:
        return Icons.wb_cloudy_rounded;
    }
  }

  // Pilih warna berdasarkan kondisi cuaca
  List<Color> getGradientColors(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return [const Color(0xFF1a237e), const Color(0xFF42a5f5)];
      case 'clouds':
        return [const Color(0xFF546e7a), const Color(0xFF90a4ae)];
      case 'rain':
      case 'drizzle':
        return [const Color(0xFF1565c0), const Color(0xFF4fc3f7)];
      case 'thunderstorm':
        return [const Color(0xFF212121), const Color(0xFF546e7a)];
      case 'snow':
        return [const Color(0xFF1565c0), const Color(0xFFe3f2fd)];
      default:
        return [const Color(0xFF1a237e), const Color(0xFF42a5f5)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final condition = weatherData?['weather']?[0]?['main'] ?? 'Clear';
    final gradientColors = getGradientColors(condition);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientColors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header: email user + tombol logout
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person, color: Colors.white70,
                            size: 18),
                        const SizedBox(width: 6),
                        Text(
                          user?.email ?? '',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: logout,
                      icon: const Icon(Icons.logout, color: Colors.white),
                      tooltip: 'Logout',
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cityController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Cari kota...',
                          hintStyle:
                              const TextStyle(color: Colors.white54),
                          prefixIcon: const Icon(Icons.search,
                              color: Colors.white54),
                          filled: true,
                          fillColor: Colors.white24,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (value) {
                          if (value.isNotEmpty) fetchWeather(value);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (cityController.text.isNotEmpty) {
                          fetchWeather(cityController.text);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white24,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cari'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Konten utama
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : errorMessage != null
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.error_outline,
                                    color: Colors.white70, size: 64),
                                const SizedBox(height: 16),
                                Text(
                                  errorMessage!,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 16),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : weatherData == null
                            ? const SizedBox()
                            : _buildWeatherContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherContent() {
    final cityName = weatherData!['name'];
    final country = weatherData!['sys']['country'];
    final temp = weatherData!['main']['temp'].round();
    final feelsLike = weatherData!['main']['feels_like'].round();
    final humidity = weatherData!['main']['humidity'];
    final windSpeed = weatherData!['wind']['speed'];
    final description = weatherData!['weather'][0]['description'];
    final condition = weatherData!['weather'][0]['main'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Nama kota
          Text(
            '$cityName, $country',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description.toString().toUpperCase(),
            style: const TextStyle(color: Colors.white70, fontSize: 14,
                letterSpacing: 2),
          ),

          const SizedBox(height: 40),

          // Icon cuaca besar
          Icon(
            getWeatherIcon(condition),
            size: 100,
            color: Colors.white,
          ),

          const SizedBox(height: 16),

          // Suhu utama
          Text(
            '$temp°C',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 72,
              fontWeight: FontWeight.w300,
            ),
          ),
          Text(
            'Terasa seperti $feelsLike°C',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),

          const SizedBox(height: 40),

          // Info tambahan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem(
                    Icons.water_drop_outlined, '$humidity%', 'Kelembaban'),
                _buildInfoItem(
                    Icons.air, '${windSpeed} m/s', 'Angin'),
                _buildInfoItem(
                    Icons.compress,
                    '${weatherData!['main']['pressure']} hPa',
                    'Tekanan'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Suhu min/max
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem(
                    Icons.arrow_downward,
                    '${weatherData!['main']['temp_min'].round()}°C',
                    'Min'),
                _buildInfoItem(
                    Icons.arrow_upward,
                    '${weatherData!['main']['temp_max'].round()}°C',
                    'Max'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}