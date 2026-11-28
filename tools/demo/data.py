# Demo restaurants used for QA and sales demos. (name, price, emoji)
RESTAURANTS = [
 dict(key='burgerlab', name='Burger Lab', code='BURGER', tagline='Smashed, stacked & delivered hot',
      address='Main Boulevard, Sahiwal', phone='+923001110001', primary=0xFFE53935, secondary=0xFFFFB300,
      emoji='🍔', delivery=150, free_above=2500, discount=10, owner='owner.burgerlab@demo.niwala.test',
      cats=[
       ('Burgers','🍔',[('Classic Beef Burger',650),('Double Smash Burger',890),('Zinger Burger',580),('Mushroom Swiss Burger',760),('BBQ Bacon Burger',820),('Crispy Chicken Burger',620),('Cheese Lava Burger',720),('Jalapeno Fire Burger',690),('Veggie Delight Burger',540),('Mega Tower Burger',1050)]),
       ('Pizza','🍕',[('Pepperoni Feast',1290),('Fajita Special',1190),('Chicken Tikka Pizza',1150),('BBQ Chicken Pizza',1220),('Margherita',950),('Veggie Supreme',1050),('Cheese Lover',1100),('Hot & Spicy',1180),('Malai Boti Pizza',1250),('Crown Crust Pizza',1490)]),
       ('Sides','🍟',[('Crispy Fries',220),('Masala Fries',250),('Cheese Fries',340),('Onion Rings',280),('Chicken Nuggets (6)',420),('Hot Wings (6)',480),('Coleslaw',150),('Garlic Bread',320),('Mozzarella Sticks',390),('Loaded Fries',460)]),
       ('Wraps & Rolls','🌯',[('Zinger Wrap',480),('Chicken Tikka Roll',420),('Beef Seekh Roll',450),('Paratha Roll',380),('Crunch Wrap',520),('Falafel Wrap',400),('Chicken Shawarma',350),('Club Sandwich',560),('Grilled Sandwich',430),('Philly Steak Wrap',640)]),
       ('Drinks & Shakes','🥤',[('Coke 345ml',120),('Sprite 345ml',120),('Fanta 345ml',120),('Mineral Water',80),('Mint Margarita',260),('Fresh Lemonade',220),('Oreo Shake',380),('Chocolate Shake',380),('Strawberry Shake',380),('Iced Tea',240)]),
      ]),
 dict(key='desidera', name='Desi Dera', code='DESIDERA', tagline='Authentic desi taste, straight from the tandoor',
      address='Railway Road, Okara', phone='+923001110002', primary=0xFF1B7F5C, secondary=0xFFC8A24B,
      emoji='🍛', delivery=100, free_above=3000, discount=5, owner='owner.desidera@demo.niwala.test',
      cats=[
       ('BBQ & Tikka','🍢',[('Chicken Tikka (2pc)',520),('Malai Boti',560),('Beef Seekh Kabab',480),('Chapli Kabab',450),('Reshmi Kabab',540),('Behari Kabab',640),('Mutton Chops',1450),('Fish Tikka',780),('Chicken Leg Piece',380),('Family BBQ Platter',1990)]),
       ('Karahi & Curries','🍲',[('Chicken Karahi (Half)',1250),('Mutton Karahi (Half)',1950),('Beef Nihari',780),('Chicken Handi',1350),('Daal Mash',420),('Butter Chicken',980),('Palak Paneer',620),('Aloo Gosht',720),('Chicken Korma',880),('Special Haleem',520)]),
       ('Rice & Biryani','🍛',[('Chicken Biryani',420),('Beef Biryani',480),('Mutton Pulao',650),('Chicken Pulao',400),('Egg Fried Rice',360),('Zarda',280),('Plain Rice',200),('Vegetable Biryani',340),('Sindhi Biryani',460),('Special Family Biryani',1350)]),
       ('Naan & Roti','🫓',[('Plain Naan',40),('Garlic Naan',90),('Butter Naan',70),('Roghni Naan',80),('Tandoori Roti',30),('Plain Paratha',60),('Lacha Paratha',90),('Kulcha',70),('Chapati',20),('Sheermal',120)]),
       ('Desserts & Drinks','🍮',[('Kheer',220),('Gulab Jamun (2)',200),('Gajar Halwa',280),('Kulfi',240),('Falooda',360),('Sweet Lassi',220),('Salted Lassi',200),('Doodh Patti Chai',120),('Rooh Afza',160),('Kashmiri Chai',180)]),
      ]),
 dict(key='sweetspot', name='Sweet Spot Cafe', code='SWEET', tagline='Coffee, cakes & slow mornings',
      address='Model Town, Faisalabad', phone='+923001110003', primary=0xFF7E57C2, secondary=0xFFF06292,
      emoji='☕', delivery=120, free_above=2000, discount=15, owner='owner.sweetspot@demo.niwala.test',
      cats=[
       ('Coffee','☕',[('Espresso',250),('Americano',300),('Cappuccino',380),('Latte',400),('Flat White',420),('Mocha',450),('Caramel Macchiato',480),('Hazelnut Latte',470),('Cold Brew',420),('Affogato',520)]),
       ('Shakes & Smoothies','🥛',[('Oreo Shake',420),('Nutella Shake',480),('Mango Smoothie',390),('Strawberry Smoothie',390),('Banana Shake',340),('Kitkat Shake',450),('Berry Blast',430),('Peanut Butter Shake',460),('Green Detox',380),('Cookies & Cream',440)]),
       ('Cakes & Pastries','🍰',[('Chocolate Fudge Slice',450),('Red Velvet Slice',480),('New York Cheesecake',520),('Tiramisu',500),('Walnut Brownie',320),('Cinnamon Roll',280),('Butter Croissant',260),('Glazed Donut',180),('Macarons (4)',560),('Blueberry Muffin',240)]),
       ('Breakfast','🥞',[('Fluffy Pancakes',620),('Belgian Waffles',680),('French Toast',560),('Eggs Benedict',720),('Cheese Omelette',420),('Avocado Toast',640),('Granola Bowl',540),('Paratha Combo',450),('Halwa Puri',480),('Full Breakfast Platter',990)]),
       ('Sandwiches & Pasta','🥪',[('Club Sandwich',620),('Grilled Chicken Panini',680),('Tuna Sandwich',560),('Caesar Salad',590),('Greek Salad',540),('Chicken Alfredo Pasta',780),('Penne Arrabbiata',690),('Creamy Mushroom Soup',390),('Mac & Cheese',640),('Lasagna',820)]),
      ]),
]
