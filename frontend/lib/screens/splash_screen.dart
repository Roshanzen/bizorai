import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final ApiService _apiService = ApiService();
  String _status = 'Connecting to backend...';
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    try {
      final _ = await _apiService.healthCheck();
      if (mounted) {
        setState(() {
          _status = 'Backend Connected ✓';
          _isConnected = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _status = 'Backend Connection Failed ✗\n${e.toString()}';
          _isConnected = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isConnected ? Icons.check_circle : Icons.error,
                size: 80,
                color: _isConnected ? Colors.green : Colors.red,
              ),
              const SizedBox(height: 24),
              Text(
                'Bizora AI',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'AI Business Platform',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 48),
              Text(
                _status,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              if (!_isConnected)
                ElevatedButton(
                  onPressed: _checkConnection,
                  child: const Text('Retry'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
