import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ── MindPulse API Service ─────────────────────────────────────
// Auto-discovers server IP on startup.
// No manual IP changes needed ever again.

class ApiService {
  static const int _port = 8000;
  static const String _fallbackIp = '127.0.0.1';
  static String _currentIp = _fallbackIp;

  // Candidate IPs to try during discovery
  static const List<String> _candidateIps = [
    // Home WiFi common IPs
    '192.168.1.2',
    '192.168.1.1',
    '192.168.1.3',
    '192.168.1.4',
    '192.168.1.5',
    // Android hotspot
    '192.168.43.1',
    '192.168.43.2',
    // Common routers
    '192.168.0.1',
    '192.168.0.2',
    '192.168.2.1',
    '192.168.2.2',
    '192.168.10.1',
    '192.168.10.2',
    '192.168.100.1',
    '192.168.100.2',
    // Huawei routers/hotspots
    '192.168.8.1',
    '192.168.8.2',
    // iPhone hotspot
    '172.20.10.1',
    '172.20.10.2',
    // Your mobile hotspot
    '10.128.131.10',
    '10.128.131.1',
    // Other 10.x ranges
    '10.0.0.1',
    '10.0.0.2',
    '10.0.2.1',
    '10.0.2.2',
    // Corporate/college networks
    '172.16.0.1',
    '172.16.1.1',
  ];
  static String get baseUrl => 'http://$_currentIp:$_port';

  // ── Auto discover server IP on app startup ──────────────────
  static Future<void> discoverServer() async {
    // Step 1: Try saved IP first (fastest)
    final prefs = await SharedPreferences.getInstance();
    final savedIp = prefs.getString('server_ip');

    if (savedIp != null) {
      final works = await _pingIp(savedIp);
      if (works) {
        _currentIp = savedIp;
        print('[ApiService] Using saved IP: $_currentIp');
        return;
      }
    }

    // Step 2: Try all candidate IPs
    for (final ip in _candidateIps) {
      final works = await _pingIp(ip);
      if (works) {
        _currentIp = ip;
        await prefs.setString('server_ip', ip);
        print('[ApiService] Discovered server at: $_currentIp');
        return;
      }
    }

    // Step 3: Scan common subnet ranges
    final found = await _scanSubnet();
    if (found != null) {
      _currentIp = found;
      await prefs.setString('server_ip', found);
      print('[ApiService] Scanned and found server at: $_currentIp');
      return;
    }

    print('[ApiService] Server not found. Using fallback.');
  }

  // Ping a single IP to check if server is there
  static Future<bool> _pingIp(String ip) async {
    try {
      final response = await http
          .get(Uri.parse('http://$ip:$_port/health'))
          .timeout(const Duration(seconds: 4));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Scan subnet for server (tries .1 to .20)
  static Future<String?> _scanSubnet() async {
    final subnets = [
      '192.168.1',
      '192.168.43',
      '192.168.0',
      '192.168.2',
      '192.168.8',
      '192.168.10',
      '192.168.100',
      '10.0.0',
      '10.0.2',
      '10.128.131',
      '172.16.0',
      '172.16.1',
      '172.20.10',
    ];

    for (final subnet in subnets) {
      final futures = List.generate(20, (i) async {
        final ip = '$subnet.${i + 1}';
        final works = await _pingIp(ip);
        return works ? ip : null;
      });

      final results = await Future.wait(futures);
      final found = results.firstWhere((r) => r != null, orElse: () => null);
      if (found != null) return found;
    }

    return null;
  }

  // ── API Methods ───────────────────────────────────────────────

  static Future<List<dynamic>> getQuestions() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/questions'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['questions'];
      }
      throw Exception('Failed to load questions');
    } catch (e) {
      throw Exception('Could not connect to server: $e');
    }
  }

  static Future<List<dynamic>> getQuestionsByCategory(String category) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/questions/$category'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['questions'];
      }
      throw Exception('Failed to load questions');
    } catch (e) {
      throw Exception('Could not connect to server: $e');
    }
  }

  static Future<Map<String, dynamic>> analyseText(
    List<Map<String, dynamic>> answers,
    String openText,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/analyse/text'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'responses': answers, 'open_text': openText}),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['report'];
      }
      throw Exception('Text analysis failed');
    } catch (e) {
      throw Exception('Could not connect to server: $e');
    }
  }

  static Future<Map<String, dynamic>> analyseFullScan(
    List<Map<String, dynamic>> answers,
    String openText,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/analyse/combined'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'responses': answers, 'open_text': openText}),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['report'];
      }
      throw Exception('Full scan analysis failed');
    } catch (e) {
      throw Exception('Could not connect to server: $e');
    }
  }

  static Future<Map<String, dynamic>> quickScan(String category) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/analyse/quick'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'category': category}),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception('Quick scan failed');
    } catch (e) {
      throw Exception('Could not connect to server: $e');
    }
  }

  static Future<bool> checkServerStatus() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
