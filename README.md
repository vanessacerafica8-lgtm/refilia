# Water Station Finder App 💧

A modern Flutter application for managing and discovering water refilling stations. Find nearby stations, compare prices, check availability, and manage your water station business.

## Features ✨

- **Browse Water Stations** - View all available water stations in a beautiful grid/list layout
- **Search & Filter** - Find stations by name, location, or type (Refilling/Delivery/Both)
- **Detailed Information** - View complete station details including:
  - Station name and location
  - Contact information
  - Operating hours
  - Multiple pricing options (per gallon, 5-gallon, slim, round containers)
  - Available gallons in stock
  - Station description and services
  - Station photos
- **Add/Edit Stations** - Easily manage water station information
- **Low Stock Alerts** - Visual indicators for stations running low on water
- **Responsive Design** - Works beautifully on mobile, tablet, and desktop

## Tech Stack 🛠️

- **Flutter** - Cross-platform UI framework
- **Supabase** - Backend database and storage
- **Provider** - State management
- **Image Picker** - Upload station photos

## Getting Started 🚀

### Prerequisites

- Flutter SDK (3.10.1 or higher)
- Dart SDK
- Supabase account

### Installation

1. **Clone the repository**
   ```bash
   cd "refilia app"
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Supabase**
   - Create a new project at [supabase.com](https://supabase.com)
   - Copy the SQL from `database_setup.sql` and run it in your Supabase SQL Editor
   - Copy the SQL from `storage_setup.sql` and run it in your Supabase SQL Editor
   - This creates the database table and image storage bucket

4. **Configure Supabase credentials**
   - Open `lib/config/supabase_config.dart`
   - Add your Supabase URL and anon key:
   ```dart
   class SupabaseConfig {
     static const String supabaseUrl = 'YOUR_SUPABASE_URL';
     static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
   }
   ```

5. **Run the app**
   ```bash
   flutter run
   ```

## Database Schema 📊

The app uses a single `water_stations` table with the following fields:

- `id` - Unique identifier (UUID)
- `station_name` - Name of the water station
- `location` - Address/location
- `contact_number` - Phone number (optional)
- `price_per_gallon` - Price per gallon
- `price_5gallon` - Price for 5-gallon container (optional)
- `price_slim` - Price for slim container (optional)
- `price_round` - Price for round container (optional)
- `available_gallons` - Current stock
- `description` - Station details (optional)
- `operating_hours` - Business hours (optional)
- `station_type` - Type: Refilling, Delivery, or Both
- `image_url` - Station photo URL (optional)
- `created_at` - Creation timestamp
- `updated_at` - Last update timestamp

## Usage 📱

### Adding a Water Station

1. Tap the **+** button (floating action button)
2. Fill in the station details:
   - Station name (required)
   - Location (required)
   - Contact number
   - Pricing information
   - Available gallons (required)
   - Operating hours
   - Description
   - Upload a photo (optional)
3. Tap **Add Station**

### Viewing Station Details

- Tap any station card to view full details
- See all pricing options, contact info, and description
- View station photo if available

### Editing a Station

- Swipe left on a station card and tap **Edit**
- Or tap a station to view details, then tap **Edit**
- Update any information and tap **Update Station**

### Deleting a Station

- Swipe left on a station card and tap **Delete**
- Or tap a station to view details, then tap **Delete**
- Confirm the deletion

### Searching

- Use the search bar at the top to find stations by name or location
- Results update in real-time as you type

### Filtering by Type

- Use the filter chips below the search bar
- Choose: All, Refilling, Delivery, or Both

## Project Structure 📁

```
lib/
├── config/
│   └── supabase_config.dart      # Supabase configuration
├── models/
│   └── water_station.dart        # Water station data model
├── providers/
│   └── water_station_provider.dart  # State management
├── screens/
│   ├── home_screen.dart          # Main screen
│   └── add_edit_station_screen.dart  # Add/edit form
├── services/
│   └── supabase_service.dart     # Database operations
├── widgets/
│   └── water_station_card.dart   # Station card widget
└── main.dart                     # App entry point
```

## Color Scheme 🎨

The app uses a water-themed blue color palette:
- Primary: `#0284C7` (Sky Blue)
- Secondary: `#0891B2` (Cyan)
- Accent: `#06B6D4` (Light Cyan)

## Contributing 🤝

Contributions are welcome! Feel free to submit issues and pull requests.

## License 📄

This project is open source and available under the MIT License.

## Support 💬

For questions or support, please open an issue in the repository.

---

Built with ❤️ using Flutter and Supabase
