-- Nepali Bazzar Category Seed Data
-- This migration loads the initial category hierarchy
-- Run after creating the categories table

INSERT INTO categories (id, parent_id, name, slug, description, icon_name, level, display_order, is_active, created_at, updated_at) VALUES

-- Level 1: Top-level categories
('cat_001', NULL, 'Textiles & Wearables', 'textiles-wearables', 'Traditional and contemporary Nepali textiles, shawls, and clothing', 'shopping_bag', 1, 1, true, NOW(), NOW()),
('cat_002', NULL, 'Handicrafts & Art', 'handicrafts-art', 'Handmade crafts, traditional art, and decorative pieces', 'palette', 1, 2, true, NOW(), NOW()),
('cat_003', NULL, 'Home Decor & Furnishings', 'home-decor-furnishings', 'Handcrafted home decoration and furnishing items', 'home', 1, 3, true, NOW(), NOW()),
('cat_004', NULL, 'Jewelry & Accessories', 'jewelry-accessories', 'Handmade jewelry and fashion accessories', 'diamond', 1, 4, true, NOW(), NOW()),
('cat_005', NULL, 'Food & Spices', 'food-spices', 'Traditional Nepali food products and spice blends', 'restaurant', 1, 5, true, NOW(), NOW()),
('cat_006', NULL, 'Books & Manuscripts', 'books-manuscripts', 'Traditional and contemporary books, manuscripts, and educational materials', 'library_books', 1, 6, true, NOW(), NOW()),
('cat_007', NULL, 'Beauty & Wellness', 'beauty-wellness', 'Natural beauty products and wellness items', 'spa', 1, 7, true, NOW(), NOW()),
('cat_008', NULL, 'Instruments & Music', 'instruments-music', 'Traditional musical instruments and music-related items', 'music_note', 1, 8, true, NOW(), NOW()),
('cat_009', NULL, 'Toys & Games', 'toys-games', 'Traditional handmade toys and games', 'toys', 1, 9, true, NOW(), NOW()),
('cat_010', NULL, 'Plants & Seeds', 'plants-seeds', 'Plants, seeds, and botanical items', 'local_florist', 1, 10, true, NOW(), NOW()),

-- Level 2: Textiles & Wearables
('cat_101', 'cat_001', 'Shawls & Wraps', 'shawls-wraps', 'Handwoven shawls including pashmina, merino, and traditional designs', 'clothes', 2, 1, true, NOW(), NOW()),
('cat_102', 'cat_001', 'Traditional Dress', 'traditional-dress', 'Ethnic Nepali clothing and ceremonial wear', 'woman', 2, 2, true, NOW(), NOW()),
('cat_103', 'cat_001', 'Scarves & Stoles', 'scarves-stoles', 'Lightweight scarves and decorative stoles', 'checkroom', 2, 3, true, NOW(), NOW()),

-- Level 3: Shawls & Wraps
('cat_111', 'cat_101', 'Pashmina Shawls', 'pashmina-shawls', 'Pure and blended pashmina shawls with intricate embroidery', NULL, 3, 1, true, NOW(), NOW()),
('cat_112', 'cat_101', 'Dhaka Shawls', 'dhaka-shawls', 'Traditional Nepali dhaka fabric shawls with geometric patterns', NULL, 3, 2, true, NOW(), NOW()),
('cat_113', 'cat_101', 'Merino & Wool', 'merino-wool', 'Warm wool and merino wraps for everyday wear', NULL, 3, 3, true, NOW(), NOW()),

-- Level 3: Traditional Dress
('cat_121', 'cat_102', 'Sarees', 'sarees', 'Traditional and contemporary sarees', NULL, 3, 1, true, NOW(), NOW()),
('cat_122', 'cat_102', 'Cholis & Blouses', 'cholis-blouses', 'Embroidered cholis and traditional blouses', NULL, 3, 2, true, NOW(), NOW()),
('cat_123', 'cat_102', 'Men''s Traditional', 'mens-traditional', 'Daura, suruwal, and other men''s traditional attire', NULL, 3, 3, true, NOW(), NOW()),

-- Level 3: Scarves & Stoles
('cat_131', 'cat_103', 'Silk Scarves', 'silk-scarves', 'Hand-painted and printed silk scarves', NULL, 3, 1, true, NOW(), NOW()),
('cat_132', 'cat_103', 'Cotton Scarves', 'cotton-scarves', 'Lightweight cotton scarves for all seasons', NULL, 3, 2, true, NOW(), NOW()),

-- Level 2: Handicrafts & Art
('cat_201', 'cat_002', 'Wood Carving', 'wood-carving', 'Traditional wood carvings and wooden art pieces', 'construction', 2, 1, true, NOW(), NOW()),
('cat_202', 'cat_002', 'Metalwork', 'metalwork', 'Copper, brass, and silver metalwork pieces', 'auto_awesome', 2, 2, true, NOW(), NOW()),
('cat_203', 'cat_002', 'Pottery & Ceramics', 'pottery-ceramics', 'Handmade pottery and ceramic ware', 'emoji_objects', 2, 3, true, NOW(), NOW()),
('cat_204', 'cat_002', 'Painting & Art', 'painting-art', 'Thangka paintings, traditional art, and original artworks', 'art_track', 2, 4, true, NOW(), NOW()),

-- Level 3: Wood Carving
('cat_211', 'cat_201', 'Decorative Panels', 'decorative-panels', 'Hand-carved wooden wall panels and door frames', NULL, 3, 1, true, NOW(), NOW()),
('cat_212', 'cat_201', 'Wooden Masks', 'wooden-masks', 'Traditional masks used in dance and ceremonial events', NULL, 3, 2, true, NOW(), NOW()),
('cat_213', 'cat_201', 'Furniture & Decor', 'wood-furniture-decor', 'Carved wooden furniture and decorative items', NULL, 3, 3, true, NOW(), NOW()),

-- Level 3: Metalwork
('cat_221', 'cat_202', 'Brass & Copper', 'brass-copper', 'Handcrafted brass and copper vessels and decorations', NULL, 3, 1, true, NOW(), NOW()),
('cat_222', 'cat_202', 'Silver Jewelry', 'silver-jewelry', 'Traditional and contemporary silver jewelry', NULL, 3, 2, true, NOW(), NOW()),
('cat_223', 'cat_202', 'Ritual Objects', 'ritual-objects', 'Ceremonial objects including bells, singing bowls, and ritual vessels', NULL, 3, 3, true, NOW(), NOW()),

-- Level 3: Pottery & Ceramics
('cat_231', 'cat_203', 'Functional Pottery', 'functional-pottery', 'Bowls, cups, and functional ceramicware', NULL, 3, 1, true, NOW(), NOW()),
('cat_232', 'cat_203', 'Decorative Ceramics', 'decorative-ceramics', 'Artistic ceramic pieces and sculptures', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Painting & Art
('cat_241', 'cat_204', 'Thangka Paintings', 'thangka-paintings', 'Traditional Buddhist religious paintings on canvas or silk', NULL, 3, 1, true, NOW(), NOW()),
('cat_242', 'cat_204', 'Contemporary Art', 'contemporary-art', 'Modern paintings and mixed media artwork', NULL, 3, 2, true, NOW(), NOW()),

-- Level 2: Home Decor & Furnishings
('cat_301', 'cat_003', 'Wall Hangings', 'wall-hangings', 'Tapestries, woven hangings, and wall art', 'wallpaper', 2, 1, true, NOW(), NOW()),
('cat_302', 'cat_003', 'Rugs & Carpets', 'rugs-carpets', 'Hand-knotted and woven carpets', 'layers', 2, 2, true, NOW(), NOW()),
('cat_303', 'cat_003', 'Cushions & Bedding', 'cushions-bedding', 'Handmade cushions, pillows, and bedding', 'bed', 2, 3, true, NOW(), NOW()),
('cat_304', 'cat_003', 'Lighting', 'lighting', 'Handcrafted lamps and lighting fixtures', 'light', 2, 4, true, NOW(), NOW()),

-- Level 3: Wall Hangings
('cat_311', 'cat_301', 'Woven Tapestries', 'woven-tapestries', 'Hand-loomed tapestries and wall textiles', NULL, 3, 1, true, NOW(), NOW()),
('cat_312', 'cat_301', 'Mandala Hangings', 'mandala-hangings', 'Mandala designs in various materials and styles', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Rugs & Carpets
('cat_321', 'cat_302', 'Hand-Knotted Carpets', 'hand-knotted-carpets', 'Traditional hand-knotted wool and silk carpets', NULL, 3, 1, true, NOW(), NOW()),
('cat_322', 'cat_302', 'Woven Rugs', 'woven-rugs', 'Flat-woven rugs with traditional patterns', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Cushions & Bedding
('cat_331', 'cat_303', 'Embroidered Cushions', 'embroidered-cushions', 'Hand-embroidered cushion covers', NULL, 3, 1, true, NOW(), NOW()),
('cat_332', 'cat_303', 'Quilted Bedding', 'quilted-bedding', 'Traditional quilted blankets and bedspreads', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Lighting
('cat_341', 'cat_304', 'Paper Lanterns', 'paper-lanterns', 'Decorative handmade paper lanterns', NULL, 3, 1, true, NOW(), NOW()),
('cat_342', 'cat_304', 'Metal Lamps', 'metal-lamps', 'Brass and copper lamps with traditional designs', NULL, 3, 2, true, NOW(), NOW()),

-- Level 2: Jewelry & Accessories
('cat_401', 'cat_004', 'Silver Jewelry', 'silver-jewelry-cat', 'Traditional and contemporary silver pieces', 'diamond', 2, 1, true, NOW(), NOW()),
('cat_402', 'cat_004', 'Beaded Jewelry', 'beaded-jewelry', 'Jewelry made with semi-precious and glass beads', 'bubble_chart', 2, 2, true, NOW(), NOW()),
('cat_403', 'cat_004', 'Fashion Accessories', 'fashion-accessories', 'Bags, belts, and other fashion items', 'backpack', 2, 3, true, NOW(), NOW()),

-- Level 3: Silver Jewelry
('cat_411', 'cat_401', 'Necklaces & Pendants', 'necklaces-pendants', 'Silver necklaces with traditional motifs', NULL, 3, 1, true, NOW(), NOW()),
('cat_412', 'cat_401', 'Rings & Bangles', 'rings-bangles', 'Rings, bangles, and wrist ornaments', NULL, 3, 2, true, NOW(), NOW()),
('cat_413', 'cat_401', 'Earrings', 'earrings', 'Traditional and modern earring designs', NULL, 3, 3, true, NOW(), NOW()),

-- Level 3: Beaded Jewelry
('cat_421', 'cat_402', 'Beaded Necklaces', 'beaded-necklaces', 'Colorful beaded necklaces and strands', NULL, 3, 1, true, NOW(), NOW()),
('cat_422', 'cat_402', 'Beaded Bracelets', 'beaded-bracelets', 'Beaded bracelets with various stone combinations', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Fashion Accessories
('cat_431', 'cat_403', 'Handwoven Bags', 'handwoven-bags', 'Traditional handwoven bags and purses', NULL, 3, 1, true, NOW(), NOW()),
('cat_432', 'cat_403', 'Embroidered Accessories', 'embroidered-accessories', 'Belts, pouches, and embroidered accessories', NULL, 3, 2, true, NOW(), NOW()),

-- Level 2: Food & Spices
('cat_501', 'cat_005', 'Spice Blends', 'spice-blends', 'Traditional Nepali spice mixtures and seasonings', 'local_florist', 2, 1, true, NOW(), NOW()),
('cat_502', 'cat_005', 'Grains & Lentils', 'grains-lentils', 'Traditional grains and pulses', 'grain', 2, 2, true, NOW(), NOW()),
('cat_503', 'cat_005', 'Prepared Foods', 'prepared-foods', 'Handmade and traditionally prepared food products', 'cake', 2, 3, true, NOW(), NOW()),

-- Level 3: Spice Blends
('cat_511', 'cat_501', 'Masalas', 'masalas', 'Traditional curry and cooking masala blends', NULL, 3, 1, true, NOW(), NOW()),
('cat_512', 'cat_501', 'Pure Spices', 'pure-spices', 'Individual pure spices like turmeric, cardamom, and cumin', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Grains & Lentils
('cat_521', 'cat_502', 'Lentils & Beans', 'lentils-beans', 'Various dals and beans for traditional cooking', NULL, 3, 1, true, NOW(), NOW()),
('cat_522', 'cat_502', 'Grains & Flour', 'grains-flour', 'Millet, buckwheat, and other traditional grains', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Prepared Foods
('cat_531', 'cat_503', 'Snacks & Sweets', 'snacks-sweets', 'Traditional sweets and savory snacks', NULL, 3, 1, true, NOW(), NOW()),
('cat_532', 'cat_503', 'Oils & Pastes', 'oils-pastes', 'Sesame oils, nut pastes, and condiments', NULL, 3, 2, true, NOW(), NOW()),

-- Level 2: Books & Manuscripts
('cat_601', 'cat_006', 'Traditional Books', 'traditional-books', 'Traditional Nepali and Sanskrit texts', 'book', 2, 1, true, NOW(), NOW()),
('cat_602', 'cat_006', 'Art Books', 'art-books', 'Books on traditional crafts, art, and techniques', 'auto_stories', 2, 2, true, NOW(), NOW()),

-- Level 3: Traditional Books
('cat_611', 'cat_601', 'Religious Texts', 'religious-texts', 'Buddhist and Hindu religious manuscripts and printed texts', NULL, 3, 1, true, NOW(), NOW()),
('cat_612', 'cat_601', 'Poetry & Literature', 'poetry-literature', 'Traditional Nepali poetry and literary works', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Art Books
('cat_621', 'cat_602', 'Craft Guides', 'craft-guides', 'Instructional books on traditional crafts and techniques', NULL, 3, 1, true, NOW(), NOW()),

-- Level 2: Beauty & Wellness
('cat_701', 'cat_007', 'Natural Skincare', 'natural-skincare', 'Herbal and natural skincare products', 'favorite', 2, 1, true, NOW(), NOW()),
('cat_702', 'cat_007', 'Ayurvedic Products', 'ayurvedic-products', 'Traditional Ayurvedic wellness products', 'healing', 2, 2, true, NOW(), NOW()),

-- Level 3: Natural Skincare
('cat_711', 'cat_701', 'Oils & Balms', 'oils-balms', 'Traditional herbal oils and balms', NULL, 3, 1, true, NOW(), NOW()),
('cat_712', 'cat_701', 'Face & Body', 'face-body', 'Natural soaps, masks, and body care', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Ayurvedic Products
('cat_721', 'cat_702', 'Herbal Supplements', 'herbal-supplements', 'Ayurvedic herbs and herbal supplements', NULL, 3, 1, true, NOW(), NOW()),
('cat_722', 'cat_702', 'Wellness Teas', 'wellness-teas', 'Herbal tea blends for wellness', NULL, 3, 2, true, NOW(), NOW()),

-- Level 2: Instruments & Music
('cat_801', 'cat_008', 'String Instruments', 'string-instruments', 'Traditional stringed instruments like sarod and sitar', 'queue_music', 2, 1, true, NOW(), NOW()),
('cat_802', 'cat_008', 'Wind Instruments', 'wind-instruments', 'Traditional wind instruments', 'wind_power', 2, 2, true, NOW(), NOW()),

-- Level 3: String Instruments
('cat_811', 'cat_801', 'Sarangi', 'sarangi', 'Traditional bowed string instrument', NULL, 3, 1, true, NOW(), NOW()),
('cat_812', 'cat_801', 'Sitars & Tambouras', 'sitars-tambouras', 'Various sitar and tamboura variations', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Wind Instruments
('cat_821', 'cat_802', 'Flutes', 'flutes', 'Bamboo flutes and traditional flutes', NULL, 3, 1, true, NOW(), NOW()),
('cat_822', 'cat_802', 'Singing Bowls', 'singing-bowls', 'Brass and bronze singing bowls', NULL, 3, 2, true, NOW(), NOW()),

-- Level 2: Toys & Games
('cat_901', 'cat_009', 'Wooden Toys', 'wooden-toys', 'Hand-carved wooden toys and figurines', 'emoji_objects', 2, 1, true, NOW(), NOW()),
('cat_902', 'cat_009', 'Traditional Games', 'traditional-games', 'Board games and traditional games', 'sports_esports', 2, 2, true, NOW(), NOW()),

-- Level 3: Wooden Toys
('cat_911', 'cat_901', 'Animal Figurines', 'animal-figurines', 'Carved wooden animals and figures', NULL, 3, 1, true, NOW(), NOW()),
('cat_912', 'cat_901', 'Educational Toys', 'educational-toys', 'Wooden puzzles and learning toys', NULL, 3, 2, true, NOW(), NOW()),

-- Level 3: Traditional Games
('cat_921', 'cat_902', 'Board Games', 'board-games', 'Traditional board games and card games', NULL, 3, 1, true, NOW(), NOW()),

-- Level 2: Plants & Seeds
('cat_1001', 'cat_010', 'Medicinal Plants', 'medicinal-plants', 'Traditional medicinal herbs and plants', 'grass', 2, 1, true, NOW(), NOW()),

-- Level 3: Medicinal Plants
('cat_1011', 'cat_1001', 'Dried Herbs', 'dried-herbs', 'Dried medicinal herbs and botanical materials', NULL, 3, 1, true, NOW(), NOW()),
('cat_1012', 'cat_1001', 'Seeds & Roots', 'seeds-roots', 'Seeds and roots for medicinal use', NULL, 3, 2, true, NOW(), NOW());

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_categories_parent_id ON categories(parent_id);
CREATE INDEX IF NOT EXISTS idx_categories_slug ON categories(slug);
CREATE INDEX IF NOT EXISTS idx_categories_is_active ON categories(is_active);
CREATE INDEX IF NOT EXISTS idx_categories_level ON categories(level);
CREATE INDEX IF NOT EXISTS idx_categories_display_order ON categories(display_order);
