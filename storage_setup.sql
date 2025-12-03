-- ============================================
-- WATER STATION MANAGEMENT SYSTEM - STORAGE SETUP
-- ============================================
-- PART 2: IMAGE STORAGE BUCKET & POLICIES
-- Run this AFTER running database_setup.sql
-- Copy and paste this script into Supabase SQL Editor
-- Then click "Run" to create the storage bucket and policies
-- ============================================

-- Step 1: Create storage bucket for water station images
INSERT INTO storage.buckets (id, name, public) 
VALUES ('water-station-images', 'water-station-images', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- Step 2: Allow public uploads (so users can add station images)
CREATE POLICY "Allow public uploads" ON storage.objects
FOR INSERT TO public
WITH CHECK (bucket_id = 'water-station-images');

-- Step 3: Allow public access to images (so everyone can view station photos)
CREATE POLICY "Allow public access" ON storage.objects
FOR SELECT TO public
USING (bucket_id = 'water-station-images');

-- Step 4: Allow public deletes (so users can remove station images)
CREATE POLICY "Allow public deletes" ON storage.objects
FOR DELETE TO public
USING (bucket_id = 'water-station-images');

-- ============================================
-- SUCCESS! Storage bucket and policies created.
-- 
-- To verify:
-- 1. Go to Storage in Supabase Dashboard
-- 2. You should see "water-station-images" bucket with a Public badge
-- 3. Click on it and go to Policies tab
-- 4. You should see 3 policies listed
-- 
-- Now update your lib/config/supabase_config.dart with your credentials
-- and run the app!
-- ============================================
