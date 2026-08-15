import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import '../models/company.dart';

class CompanyTestScreen extends StatefulWidget {
  const CompanyTestScreen({super.key});

  @override
  State<CompanyTestScreen> createState() => _CompanyTestScreenState();
}

class _CompanyTestScreenState extends State<CompanyTestScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _industryController = TextEditingController();

  String _status = '';
  bool _isLoading = false;
  Company? _createdCompany;
  List<Company> _companies = [];

  @override
  void initState() {
    super.initState();
    _loadCompanies();
  }

  Future<void> _loadCompanies() async {
    final authProvider = context.read<AuthProvider>();
    final token = await authProvider.getAccessToken();

    setState(() => _isLoading = true);
    try {
      final companies = await _apiService.getCompanies(accessToken: token);
      if (mounted) {
        setState(() {
          _companies = companies;
          _status = 'Loaded ${companies.length} companies';
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _status = 'Error: ${e.message}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _createCompany() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _status = 'Please enter a company name');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final token = await authProvider.getAccessToken();

    setState(() => _isLoading = true);
    try {
      final company = await _apiService.createCompany(
        accessToken: token,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        industry: _industryController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _createdCompany = company;
          _status = 'Company created: ${company.name} (ID: ${company.id})';
          _nameController.clear();
          _descriptionController.clear();
          _industryController.clear();
        });
        _loadCompanies();
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _status = 'Error: ${e.message}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteCompany(int id) async {
    final authProvider = context.read<AuthProvider>();
    final token = await authProvider.getAccessToken();

    setState(() => _isLoading = true);
    try {
      await _apiService.deleteCompany(id, accessToken: token);
      if (mounted) {
        setState(() {
          _status = 'Company deleted';
          _createdCompany = null;
        });
        _loadCompanies();
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _status = 'Error: ${e.message}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Company API Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await authProvider.logout();
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (user != null)
              Text('Logged in as: ${user.email}', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Company Name *'),
              enabled: !_isLoading,
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              enabled: !_isLoading,
              maxLines: 3,
            ),
            TextField(
              controller: _industryController,
              decoration: const InputDecoration(labelText: 'Industry'),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _createCompany,
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create Company'),
            ),
            const SizedBox(height: 24),
            if (_status.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  _status,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            if (_createdCompany != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Last Created:', style: Theme.of(context).textTheme.titleSmall),
                      Text('${_createdCompany!.name} (ID: ${_createdCompany!.id})'),
                      Text('Industry: ${_createdCompany!.industry}'),
                      TextButton(
                        onPressed: () => _deleteCompany(_createdCompany!.id),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('All Companies:', style: Theme.of(context).textTheme.titleMedium),
            Expanded(
              child: ListView.builder(
                itemCount: _companies.length,
                itemBuilder: (context, index) {
                  final company = _companies[index];
                  return ListTile(
                    title: Text(company.name),
                    subtitle: Text('${company.industry} | ${company.ownerEmail}'),
                    trailing: Text('ID: ${company.id}'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
