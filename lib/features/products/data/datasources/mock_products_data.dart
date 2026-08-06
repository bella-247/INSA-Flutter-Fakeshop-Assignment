const List<Map<String, dynamic>> mockProductMaps = [
  {
    'id': 1,
    'title': 'Fjallraven - Foldsack No. 1 Backpack',
    'price': 109.95,
    'description':
        'Your perfect pack for everyday use and walks in the forest.',
    'category': "men's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_14ce4fc18-1783640188350.png',
    'rating': {'rate': 3.9, 'count': 120},
    'semanticLabel': 'Dark green foldsack backpack with multiple compartments',
  },
  {
    'id': 2,
    'title': 'Mens Casual Premium Slim Fit T-Shirts',
    'price': 22.3,
    'description': 'Slim-fitting style, contrast raglan long sleeve.',
    'category': "men's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_136745af3-1772293160467.png',
    'rating': {'rate': 4.1, 'count': 259},
    'semanticLabel': 'Light grey slim fit t-shirt on white background',
  },
  {
    'id': 3,
    'title': 'Mens Cotton Jacket',
    'price': 55.99,
    'description': 'Great outerwear jackets for Spring/Autumn/Winter.',
    'category': "men's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_19894b392-1784742169369.png',
    'rating': {'rate': 4.7, 'count': 500},
    'semanticLabel': 'Dark navy cotton jacket with zipper front',
  },
  {
    'id': 4,
    'title': 'Mens Casual Slim Fit',
    'price': 15.99,
    'description':
        'The color could be slightly different between on the screen.',
    'category': "men's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_15075f563-1772112163660.png',
    'rating': {'rate': 2.1, 'count': 430},
    'semanticLabel': 'Light blue casual slim fit shirt on hanger',
  },
  {
    'id': 5,
    'title': "John Hardy Women's Legends Naga Gold & Silver Dragon",
    'price': 695.0,
    'description': 'From our Legends Collection, the Naga was inspired.',
    'category': 'jewelery',
    'image': 'https://images.unsplash.com/photo-1608377504299-79bbcab9f9f3',
    'rating': {'rate': 4.6, 'count': 400},
    'semanticLabel': 'Gold and silver dragon bracelet on black surface',
  },
  {
    'id': 6,
    'title': 'Solid Gold Petite Micropave',
    'price': 168.0,
    'description':
        'Satisfaction Guaranteed. Return or exchange any order within 30 days.',
    'category': 'jewelery',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_137262297-1772669524902.png',
    'rating': {'rate': 3.9, 'count': 70},
    'semanticLabel': 'Small gold ring with micropave diamond setting',
  },
  {
    'id': 7,
    'title': 'White Gold Plated Princess',
    'price': 9.99,
    'description':
        'Classic Created Wedding Engagement Solitaire Diamond Promise Ring.',
    'category': 'jewelery',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1f84da66d-178212081503.png',
    'rating': {'rate': 3.0, 'count': 400},
    'semanticLabel': 'White gold plated princess cut diamond ring',
  },
  {
    'id': 8,
    'title': 'Pierced Owl Rose Gold Plated Stainless Steel',
    'price': 10.99,
    'description': 'Rose Gold Plated Double Flared Tunnel Plug Earrings.',
    'category': 'jewelery',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_151401661-1772171084930.png',
    'rating': {'rate': 1.9, 'count': 100},
    'semanticLabel': 'Rose gold stainless steel tunnel earrings pair',
  },
  {
    'id': 9,
    'title': 'WD 2TB Elements Portable External Hard Drive - USB 3.0',
    'price': 64.0,
    'description': 'USB 3.0 and USB 2.0 Compatibility Fast data transfers.',
    'category': 'electronics',
    'image': 'https://images.unsplash.com/photo-1616740480090-96de689034fe',
    'rating': {'rate': 3.3, 'count': 203},
    'semanticLabel':
        'Black WD portable external hard drive on white background',
  },
  {
    'id': 10,
    'title': 'SanDisk SSD PLUS 1TB Internal SSD - SATA III 6 Gb/s',
    'price': 109.0,
    'description': 'Easy upgrade for faster boot up, shutdown, loading.',
    'category': 'electronics',
    'image': 'https://images.unsplash.com/photo-1633226551055-b845fea2fd5a',
    'rating': {'rate': 2.9, 'count': 470},
    'semanticLabel': 'SanDisk SSD Plus 1TB internal solid state drive',
  },
  {
    'id': 11,
    'title': 'Silicon Power 256GB SSD 3D NAND',
    'price': 109.0,
    'description': 'Upgrade your system with the Silicon Power 256GB SSD.',
    'category': 'electronics',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1db670192-1772398841696.png',
    'rating': {'rate': 4.8, 'count': 319},
    'semanticLabel': 'Silicon Power 256GB 3D NAND SSD drive silver',
  },
  {
    'id': 12,
    'title': 'WD 4TB Gaming Drive Works with Playstation 4',
    'price': 114.0,
    'description': 'Expand your PS4 gaming experience, Play anywhere.',
    'category': 'electronics',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_12f8c6f0d-1785655771292.png',
    'rating': {'rate': 4.8, 'count': 400},
    'semanticLabel':
        'WD 4TB gaming external drive in black with PlayStation branding',
  },
  {
    'id': 13,
    'title': 'Acer SB220Q bi 21.5 inches Full HD (1920 x 1080) IPS Ultra-Thin',
    'price': 599.0,
    'description': '21. 5 inches Full HD (1920 x 1080) widescreen IPS display.',
    'category': 'electronics',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1490125d1-1772836060302.png',
    'rating': {'rate': 2.9, 'count': 250},
    'semanticLabel': 'Acer ultra-thin 21.5 inch IPS monitor with narrow bezels',
  },
  {
    'id': 14,
    'title': 'Samsung 49-Inch CHG90 144Hz Curved Gaming Monitor',
    'price': 999.99,
    'description': '49 INCH SUPER ULTRAWIDE: Massive 32:9 ratio screen.',
    'category': 'electronics',
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1a51a428a-1772154969928.png',
    'rating': {'rate': 2.2, 'count': 140},
    'semanticLabel':
        'Samsung 49-inch curved ultra-wide gaming monitor in black',
  },
  {
    'id': 15,
    'title': "BIYLACLESEN Women's 3-in-1 Snowboard Jacket",
    'price': 56.99,
    'description':
        'Note: The Jackets is US standard size, There are some difference.',
    'category': "women's clothing",
    'image': 'https://images.unsplash.com/photo-1647675944520-d640e0866f0d',
    'rating': {'rate': 2.6, 'count': 235},
    'semanticLabel': "Purple and black women's 3-in-1 snowboard jacket",
  },
  {
    'id': 16,
    'title':
        "Lock and Love Women's Removable Hooded Faux Leather Moto Biker Jacket",
    'price': 29.95,
    'description': '100% POLYURETHANE(shell) 100% POLYESTER(lining).',
    'category': "women's clothing",
    'image':
        'https://img.rocket.new/generatedImages/rocket_gen_img_1fa6baff6-1773528679618.png',
    'rating': {'rate': 2.9, 'count': 340},
    'semanticLabel':
        "Black faux leather women's moto biker jacket with removable hood",
  },
];
