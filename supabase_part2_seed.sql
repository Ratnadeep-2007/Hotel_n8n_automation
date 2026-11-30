-- ====================================================================
-- PART 2: INSERT MENU ITEMS & POLICIES (Run after Part 1)
-- ====================================================================

INSERT INTO menu_catalog (category, item_name, description, price, dietary, is_available, notes) VALUES
('Starters', 'Paneer Tikka', 'Marinated cottage cheese cubes grilled in tandoor', 320, 'Veg', TRUE, 'Served with mint chutney'),
('Starters', 'Crispy Corn', 'Crispy fried sweet corn tossed with bell peppers and pepper', 280, 'Veg', TRUE, 'Mild spicy'),
('Starters', 'Chicken Seekh Kebab', 'Minced spiced chicken skewers char-grilled', 390, 'Non-Veg', TRUE, 'Chef Special'),
('Starters', 'Amritsari Fish Fry', 'Crispy battered fish fillets with carom seeds', 440, 'Non-Veg', TRUE, 'Spiced tartar'),
('Main Course', 'Butter Chicken', 'Tender chicken simmered in rich creamy tomato butter gravy', 480, 'Non-Veg', TRUE, 'Signature Dish'),
('Main Course', 'Mutton Rogan Josh', 'Slow-cooked tender mutton in aromatic whole spices', 560, 'Non-Veg', TRUE, 'Medium Spicy'),
('Main Course', 'Paneer Butter Masala', 'Fresh paneer cubes in creamy cashew tomato gravy', 380, 'Veg', TRUE, 'House Specialty'),
('Main Course', 'Dal Makhani', 'Slow cooked black lentils with fresh churned butter and cream', 340, 'Veg', TRUE, 'Slow-cooked'),
('Main Course', 'Kadhai Paneer', 'Paneer cooked with bell peppers, onions and crushed spices', 360, 'Veg', TRUE, 'Spicy'),
('Breads', 'Butter Naan', 'Leavened flatbread brushed with fresh butter', 60, 'Veg', TRUE, 'Fresh from tandoor'),
('Breads', 'Garlic Naan', 'Leavened flatbread topped with minced garlic and cilantro', 80, 'Veg', TRUE, 'Crispy'),
('Breads', 'Tandoori Roti', 'Whole wheat flatbread baked in traditional tandoor', 40, 'Veg', TRUE, 'Plain or butter'),
('Breads', 'Laccha Paratha', 'Multi-layered flaky whole wheat bread', 70, 'Veg', TRUE, 'Crispy layered'),
('Rice & Biryani', 'Chicken Dum Biryani', 'Fragrant basmati rice layered with spiced chicken and saffron', 450, 'Non-Veg', TRUE, 'Served with Raita'),
('Rice & Biryani', 'Veg Dum Biryani', 'Fresh vegetables and basmati rice slow-cooked in sealed pot', 360, 'Veg', TRUE, 'Served with Raita'),
('Rice & Biryani', 'Jeera Rice', 'Basmati rice tempered with roasted cumin seeds and ghee', 220, 'Veg', TRUE, 'Light and fluffy'),
('Beverages', 'Mango Lassi', 'Thick sweet yogurt drink blended with mango pulp', 140, 'Veg', TRUE, 'Chilled'),
('Beverages', 'Masala Lemonade', 'Fresh lemon juice with mint and roasted cumin soda', 110, 'Veg', TRUE, 'Refreshing'),
('Beverages', 'Cold Coffee', 'Brewed espresso blended with milk and vanilla ice cream', 180, 'Veg', TRUE, 'Cold brew'),
('Desserts', 'Gulab Jamun (2 pcs)', 'Warm milk dumplings soaked in cardamom sugar syrup', 120, 'Veg', TRUE, 'Warm'),
('Desserts', 'Rasmalai (2 pcs)', 'Soft cottage cheese discs in saffron pistachio milk', 150, 'Veg', TRUE, 'Chilled'),
('Policy', 'Operating Hours', 'Open daily for Lunch 11:00 AM - 3:30 PM and Dinner 7:00 PM - 11:00 PM', 0, 'General', TRUE, 'Last order 10:30 PM'),
('Policy', 'Reservation Policy', 'Tables are held for up to 15 minutes past reserved time', 0, 'General', TRUE, 'Max party 25'),
('Policy', 'Parking Info', 'Valet parking available for all dining guests', 0, 'General', TRUE, 'Complimentary');
