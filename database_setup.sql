-- ============================================
-- WATER STATION MANAGEMENT SYSTEM - DATABASE SETUP
-- ============================================
-- PART 1: DATABASE TABLES
-- Copy and paste this script into Supabase SQL Editor
-- Then click "Run" to create the database table
-- ============================================

-- Step 1: Drop old table if exists (optional)
DROP TABLE IF EXISTS inventory_items CASCADE;

-- Step 2: Create water_stations table
CREATE TABLE water_stations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  station_name TEXT NOT NULL,
  location TEXT NOT NULL,
  contact_number TEXT,
  price_per_gallon DECIMAL(10,2) NOT NULL DEFAULT 0,
  price_5gallon DECIMAL(10,2) DEFAULT 0,
  price_slim DECIMAL(10,2) DEFAULT 0,
  price_round DECIMAL(10,2) DEFAULT 0,
  available_gallons INTEGER NOT NULL DEFAULT 0,
  description TEXT,
  operating_hours TEXT,
  station_type TEXT DEFAULT 'Refilling',
  image_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Step 3: Enable Row Level Security
ALTER TABLE water_stations ENABLE ROW LEVEL SECURITY;

-- Step 4: Create policy to allow all operations
CREATE POLICY "Allow all operations" 
ON water_stations 
FOR ALL 
USING (true);

-- Step 5: Create index for better performance
CREATE INDEX idx_water_stations_location ON water_stations(location);
CREATE INDEX idx_water_stations_created_at ON water_stations(created_at DESC);
CREATE INDEX idx_water_stations_type ON water_stations(station_type);

-- Step 6: Insert sample data (optional - for testing)
INSERT INTO water_stations (station_name, location, contact_number, price_per_gallon, price_5gallon, price_slim, price_round, available_gallons, description, operating_hours, station_type) VALUES
('AquaPure Refilling Station', '123 Main Street, Manila', '0917-123-4567', 25.00, 120.00, 100.00, 110.00, 5000, 'Premium purified water with 8-stage filtration. Free delivery for orders above 10 gallons.', '7:00 AM - 8:00 PM', 'Both'),
('Crystal Clear Water', '456 Rizal Avenue, Quezon City', '0918-234-5678', 20.00, 95.00, 85.00, 90.00, 3500, 'Affordable and clean drinking water. Walk-in and delivery available.', '6:00 AM - 9:00 PM', 'Both'),
('Blue Wave Station', '789 Bonifacio Street, Makati', '0919-345-6789', 30.00, 140.00, 120.00, 130.00, 4200, 'Alkaline water with minerals. Health-certified and laboratory tested.', '8:00 AM - 7:00 PM', 'Refilling'),
('Fresh Flow Refilling', '321 Luna Street, Pasig', '0920-456-7890', 22.00, 105.00, 90.00, 95.00, 6000, '24/7 water refilling station with automated dispensers.', '24 Hours', 'Both'),
('Pure Drop Water Hub', '654 Aguinaldo Highway, Cavite', '0921-567-8901', 18.00, 85.00, 75.00, 80.00, 8000, 'Largest water station in Cavite. Bulk orders welcome with discounts.', '5:00 AM - 10:00 PM', 'Both'),
('Mountain Spring Station', '987 Magsaysay Blvd, Caloocan', '0922-678-9012', 28.00, 130.00, 110.00, 120.00, 2500, 'Natural spring water source. Eco-friendly containers available.', '7:00 AM - 6:00 PM', 'Refilling');

-- ============================================
-- SUCCESS! Database tables created.
-- Next: Run the storage_setup.sql file for image storage
-- ============================================
