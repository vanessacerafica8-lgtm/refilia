import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/water_station.dart';
import '../providers/water_station_provider.dart';
import '../services/supabase_service.dart';

class AddEditStationScreen extends StatefulWidget {
  final WaterStation? station;

  const AddEditStationScreen({super.key, this.station});

  @override
  State<AddEditStationScreen> createState() => _AddEditStationScreenState();
}

class _AddEditStationScreenState extends State<AddEditStationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabaseService = SupabaseService();
  late TextEditingController _stationNameController;
  late TextEditingController _locationController;
  late TextEditingController _contactController;
  late TextEditingController _pricePerGallonController;
  late TextEditingController _price5GallonController;
  late TextEditingController _priceSlimController;
  late TextEditingController _priceRoundController;
  late TextEditingController _availableGallonsController;
  late TextEditingController _descriptionController;
  late TextEditingController _operatingHoursController;
  String _selectedType = 'Refilling';
  bool _isLoading = false;

  Uint8List? _selectedImageBytes;
  String? _existingImageUrl;
  bool _imageRemoved = false;

  final List<String> _types = ['Refilling', 'Delivery', 'Both'];

  @override
  void initState() {
    super.initState();
    _stationNameController = TextEditingController(text: widget.station?.stationName ?? '');
    _locationController = TextEditingController(text: widget.station?.location ?? '');
    _contactController = TextEditingController(text: widget.station?.contactNumber ?? '');
    _pricePerGallonController = TextEditingController(
      text: widget.station?.pricePerGallon.toString() ?? '0.00',
    );
    _price5GallonController = TextEditingController(
      text: widget.station?.price5Gallon?.toString() ?? '',
    );
    _priceSlimController = TextEditingController(
      text: widget.station?.priceSlim?.toString() ?? '',
    );
    _priceRoundController = TextEditingController(
      text: widget.station?.priceRound?.toString() ?? '',
    );
    _availableGallonsController = TextEditingController(
      text: widget.station?.availableGallons.toString() ?? '0',
    );
    _descriptionController = TextEditingController(text: widget.station?.description ?? '');
    _operatingHoursController = TextEditingController(text: widget.station?.operatingHours ?? '');
    _selectedType = widget.station?.stationType ?? 'Refilling';
    _existingImageUrl = widget.station?.imageUrl;
  }

  @override
  void dispose() {
    _stationNameController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    _pricePerGallonController.dispose();
    _price5GallonController.dispose();
    _priceSlimController.dispose();
    _priceRoundController.dispose();
    _availableGallonsController.dispose();
    _descriptionController.dispose();
    _operatingHoursController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
          _imageRemoved = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageBytes = null;
      _imageRemoved = true;
    });
  }

  Future<void> _saveStation() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String? imageUrl = _existingImageUrl;

      if (_selectedImageBytes != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await _supabaseService.uploadImage(_selectedImageBytes!, fileName);
      } else if (_imageRemoved) {
        imageUrl = null;
      }

      final station = WaterStation(
        id: widget.station?.id ?? '',
        stationName: _stationNameController.text.trim(),
        location: _locationController.text.trim(),
        contactNumber: _contactController.text.trim().isEmpty ? null : _contactController.text.trim(),
        pricePerGallon: double.parse(_pricePerGallonController.text.trim()),
        price5Gallon: _price5GallonController.text.trim().isEmpty 
            ? null 
            : double.parse(_price5GallonController.text.trim()),
        priceSlim: _priceSlimController.text.trim().isEmpty 
            ? null 
            : double.parse(_priceSlimController.text.trim()),
        priceRound: _priceRoundController.text.trim().isEmpty 
            ? null 
            : double.parse(_priceRoundController.text.trim()),
        availableGallons: int.parse(_availableGallonsController.text.trim()),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        operatingHours: _operatingHoursController.text.trim().isEmpty ? null : _operatingHoursController.text.trim(),
        stationType: _selectedType,
        imageUrl: imageUrl,
        createdAt: widget.station?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.station == null) {
        await context.read<WaterStationProvider>().addWaterStation(station);
      } else {
        await context.read<WaterStationProvider>().updateWaterStation(widget.station!.id, station);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.station == null ? 'Station added!' : 'Station updated!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.primary.withOpacity(0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.station == null ? Icons.add_business_rounded : Icons.edit_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.station == null ? 'Add Water Station' : 'Edit Station',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Image Picker
                      _buildImagePicker(),
                      const SizedBox(height: 24),
                      
                      // Basic Info
                      TextFormField(
                        controller: _stationNameController,
                        decoration: InputDecoration(
                          labelText: 'Station Name *',
                          prefixIcon: const Icon(Icons.store_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (value) => value?.trim().isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _locationController,
                        decoration: InputDecoration(
                          labelText: 'Location/Address *',
                          prefixIcon: const Icon(Icons.location_on_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        maxLines: 2,
                        validator: (value) => value?.trim().isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _contactController,
                        decoration: InputDecoration(
                          labelText: 'Contact Number',
                          prefixIcon: const Icon(Icons.phone_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      
                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: InputDecoration(
                          labelText: 'Station Type',
                          prefixIcon: const Icon(Icons.category_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: _types.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                        onChanged: (value) => setState(() => _selectedType = value!),
                      ),
                      const SizedBox(height: 24),
                      
                      // Pricing Section
                      Text('Pricing', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[800])),
                      const SizedBox(height: 12),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _pricePerGallonController,
                              decoration: InputDecoration(
                                labelText: 'Per Gallon *',
                                prefixText: '₱',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              validator: (value) => value?.trim().isEmpty ?? true ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _price5GallonController,
                              decoration: InputDecoration(
                                labelText: '5-Gallon',
                                prefixText: '₱',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceSlimController,
                              decoration: InputDecoration(
                                labelText: 'Slim',
                                prefixText: '₱',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _priceRoundController,
                              decoration: InputDecoration(
                                labelText: 'Round',
                                prefixText: '₱',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Stock & Details
                      TextFormField(
                        controller: _availableGallonsController,
                        decoration: InputDecoration(
                          labelText: 'Available Gallons *',
                          prefixIcon: const Icon(Icons.water_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) => value?.trim().isEmpty ?? true ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _operatingHoursController,
                        decoration: InputDecoration(
                          labelText: 'Operating Hours',
                          hintText: 'e.g., 7:00 AM - 8:00 PM',
                          prefixIcon: const Icon(Icons.access_time_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          hintText: 'Services, features, special offers...',
                          prefixIcon: const Icon(Icons.description_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        maxLines: 4,
                      ),
                      const SizedBox(height: 24),
                      
                      ElevatedButton(
                        onPressed: _isLoading ? null : _saveStation,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(widget.station == null ? Icons.add_rounded : Icons.check_rounded),
                                  const SizedBox(width: 8),
                                  Text(
                                    widget.station == null ? 'Add Station' : 'Update Station',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                      ),
                    ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    final hasImage = _selectedImageBytes != null || (_existingImageUrl != null && !_imageRemoved);
    
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.blue.shade200, width: 2),
        ),
        child: hasImage
            ? Stack(
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _selectedImageBytes != null
                          ? Image.memory(_selectedImageBytes!, height: 176, fit: BoxFit.contain)
                          : Image.network(_existingImageUrl!, height: 176, fit: BoxFit.contain),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Row(
                      children: [
                        _buildImageButton(Icons.edit_rounded, _pickImage),
                        const SizedBox(width: 8),
                        _buildImageButton(Icons.delete_rounded, _removeImage, isDelete: true),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_rounded, size: 48, color: Colors.blue[300]),
                  const SizedBox(height: 12),
                  Text('Tap to add station image', style: TextStyle(color: Colors.blue[700])),
                ],
              ),
      ),
    );
  }

  Widget _buildImageButton(IconData icon, VoidCallback onTap, {bool isDelete = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDelete ? Colors.red : Colors.black87,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}
