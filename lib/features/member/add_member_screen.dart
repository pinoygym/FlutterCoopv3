import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';
import '../philippines_settings/models/philippines_settings_models.dart';

class AddMemberScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? member;
  const AddMemberScreen({super.key, this.member});

  @override
  ConsumerState<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends ConsumerState<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _bioController = TextEditingController();
  String _role = 'MEMBER';
  String _status = 'PENDING';
  bool _isLoading = false;

  // Philippines Settings
  Region? _selectedRegion;
  Province? _selectedProvince;
  City? _selectedCity;
  Barangay? _selectedBarangay;

  List<Region> _regions = [];
  List<Province> _provinces = [];
  List<City> _cities = [];
  List<Barangay> _barangays = [];

  final List<String> _roles = [
    'ADMIN',
    'MEMBER',
    'FARMER',
    'TRADER',
    'INVESTOR',
  ];
  final List<String> _statuses = ['ACTIVE', 'INACTIVE', 'PENDING'];

  @override
  void initState() {
    super.initState();
    if (widget.member != null) {
      _nameController.text = widget.member!['name'] as String? ?? '';
      _emailController.text = widget.member!['email'] as String? ?? '';
      _phoneController.text = widget.member!['phone'] as String? ?? '';
      _addressController.text = widget.member!['address'] as String? ?? '';
      _bioController.text = widget.member!['bio'] as String? ?? '';
      _role = widget.member!['role'] as String? ?? 'MEMBER';
      _status = widget.member!['status'] as String? ?? 'PENDING';
    }

    _loadRegions();
  }

  void _loadRegions() {
    final service = ref.read(philippinesSettingsServiceProvider);
    setState(() {
      _regions = service.getRegions();
    });
  }

  void _onRegionChanged(Region? region) {
    if (region == null) return;
    final service = ref.read(philippinesSettingsServiceProvider);
    setState(() {
      _selectedRegion = region;
      _selectedProvince = null;
      _selectedCity = null;
      _selectedBarangay = null;
      _provinces = service.getProvinces(region.code);
      _cities = [];
      _barangays = [];
      _updateAddressController();
    });
  }

  void _onProvinceChanged(Province? province) {
    if (province == null) return;
    final service = ref.read(philippinesSettingsServiceProvider);
    setState(() {
      _selectedProvince = province;
      _selectedCity = null;
      _selectedBarangay = null;
      _cities = service.getCities(province.code);
      _barangays = [];
      _updateAddressController();
    });
  }

  void _onCityChanged(City? city) {
    if (city == null) return;
    final service = ref.read(philippinesSettingsServiceProvider);
    setState(() {
      _selectedCity = city;
      _selectedBarangay = null;
      _barangays = service.getBarangays(city.code);
      _updateAddressController();
    });
  }

  void _onBarangayChanged(Barangay? barangay) {
    if (barangay == null) return;
    setState(() {
      _selectedBarangay = barangay;
      _updateAddressController();
    });
  }

  void _updateAddressController() {
    final parts = [
      if (_selectedBarangay != null) _selectedBarangay!.name,
      if (_selectedCity != null) _selectedCity!.name,
      if (_selectedProvince != null) _selectedProvince!.name,
      if (_selectedRegion != null) _selectedRegion!.name,
    ];
    _addressController.text = parts.join(', ');
  }

  Future<void> _saveMember() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(memberRepositoryProvider);

      final data = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
        'phone': _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        'address': _addressController.text.trim().isNotEmpty
            ? _addressController.text.trim()
            : null,
        'role': _role,
        'status': _status,
        'bio': _bioController.text.trim().isNotEmpty
            ? _bioController.text.trim()
            : null,
      };

      if (widget.member != null) {
        await repository.updateMember(widget.member!['id'], data);
      } else {
        await repository.createMember(data);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Member ${widget.member != null ? 'updated' : 'added'} successfully!',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving member: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.member != null ? 'Edit Member' : 'Add Member'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter full name'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                ),
                items: _roles
                    .map(
                      (role) =>
                          DropdownMenuItem(value: role, child: Text(role)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _role = value!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: _statuses
                    .map(
                      (status) =>
                          DropdownMenuItem(value: status, child: Text(status)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _status = value!),
              ),
              const SizedBox(height: 16),
              const Text(
                'Address Selection (Philippines)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<Region>(
                value: _selectedRegion,
                decoration: const InputDecoration(
                  labelText: 'Region',
                  border: OutlineInputBorder(),
                ),
                items: _regions
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(
                          r.regionName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: _onRegionChanged,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Province>(
                value: _selectedProvince,
                decoration: const InputDecoration(
                  labelText: 'Province',
                  border: OutlineInputBorder(),
                ),
                items: _provinces
                    .map(
                      (p) => DropdownMenuItem(
                        value: p,
                        child: Text(p.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: _selectedRegion == null ? null : _onProvinceChanged,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<City>(
                value: _selectedCity,
                decoration: const InputDecoration(
                  labelText: 'City/Municipality',
                  border: OutlineInputBorder(),
                ),
                items: _cities
                    .map(
                      (c) => DropdownMenuItem(
                        value: c,
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: _selectedProvince == null ? null : _onCityChanged,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Barangay>(
                value: _selectedBarangay,
                decoration: const InputDecoration(
                  labelText: 'Barangay',
                  border: OutlineInputBorder(),
                ),
                items: _barangays
                    .map(
                      (b) => DropdownMenuItem(
                        value: b,
                        child: Text(b.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: _selectedCity == null ? null : _onBarangayChanged,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Full Address (Auto-populated)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                readOnly: true,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bioController,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveMember,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Member'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
