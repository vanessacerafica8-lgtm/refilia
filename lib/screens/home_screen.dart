import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/water_station_provider.dart';
import '../widgets/water_station_card.dart';
import 'add_edit_station_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedType = 'All';
  final List<String> _types = ['All', 'Refilling', 'Delivery', 'Both'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<WaterStationProvider>().fetchWaterStations());
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, bool isCompact) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 400;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 1200;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: false,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFE0F2FE), // Light blue
              const Color(0xFFF1F5F9), // Light gray
            ],
          ),
        ),
        child: Column(
          children: [
            // AppBar replacement
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(isMobile ? 6 : 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.primary.withOpacity(0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(isMobile ? 8 : 12),
                        ),
                        child: Icon(
                          Icons.water_drop_rounded,
                          color: Colors.white,
                          size: isMobile ? 18 : 24,
                        ),
                      ),
                      SizedBox(width: isMobile ? 8 : 12),
                      Text(
                        isMobile ? 'Refilia' : 'Refilia App',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 22 : 28,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded),
                        onPressed: () => context.read<WaterStationProvider>().fetchWaterStations(),
                        tooltip: 'Refresh',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            Expanded(
              child: Column(
                children: [

          // Stats Cards - Compact horizontal layout
          Consumer<WaterStationProvider>(
            builder: (context, provider, child) {
              final totalStations = provider.totalStationsCount;
              final totalGallons = provider.totalAvailableGallons;
              final lowStock = provider.lowStockStations.length;
              
              return Container(
                padding: EdgeInsets.fromLTRB(isMobile ? 12 : 16, 8, isMobile ? 12 : 16, 8),
                child: Row(
                  children: [
                    _buildStatCard(
                      'Stations',
                      totalStations.toString(),
                      Icons.store_rounded,
                      const Color(0xFF0284C7),
                      isMobile,
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      'Gallons',
                      NumberFormat.compact().format(totalGallons),
                      Icons.water_rounded,
                      const Color(0xFF0891B2),
                      isMobile,
                    ),
                    const SizedBox(width: 8),
                    _buildStatCard(
                      'Low Stock',
                      lowStock.toString(),
                      Icons.warning_rounded,
                      lowStock > 0 ? const Color(0xFFEF4444) : const Color(0xFF6B7280),
                      isMobile,
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Consumer<WaterStationProvider>(
              builder: (context, provider, child) {
                return TextField(
                  onChanged: (value) => provider.setSearchQuery(value),
                  decoration: InputDecoration(
                    hintText: 'Search stations by name or location...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: provider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () => provider.setSearchQuery(''),
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Type Filter
          Container(
            height: 50,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _types.length,
              itemBuilder: (context, index) {
                final type = _types[index];
                final isSelected = type == _selectedType;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      type,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = type;
                      });
                    },
                    selectedColor: Theme.of(context).colorScheme.primary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey[700],
                    ),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: isSelected 
                          ? Theme.of(context).colorScheme.primary 
                          : Colors.grey.shade300,
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Stations List
          Expanded(
            child: Consumer<WaterStationProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${provider.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => provider.fetchWaterStations(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                var stations = provider.filteredStations;
                if (_selectedType != 'All') {
                  stations = stations.where((s) => s.stationType == _selectedType).toList();
                }

                if (stations.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.water_drop_outlined,
                            size: 64,
                            color: Colors.blue[300],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No stations found',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap the + button to add a water station',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (isMobile) {
                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: stations.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: WaterStationCard(station: stations[index]),
                      );
                    },
                  );
                }
                
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 3 : (isTablet ? 2 : 2),
                    childAspectRatio: isDesktop ? 1.1 : (isTablet ? 0.95 : 0.85),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: stations.length,
                  itemBuilder: (context, index) {
                    return WaterStationCard(station: stations[index]);
                  },
                );
              },
            ),
          ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isMobile 
        ? FloatingActionButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const AddEditStationScreen(),
              );
            },
            elevation: 4,
            child: const Icon(Icons.add),
          )
        : FloatingActionButton.extended(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const AddEditStationScreen(),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Station'),
            elevation: 4,
          ),
    );
  }
}
