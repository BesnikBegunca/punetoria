/// Çmimet mbahen në cent, që totalet të dalin gjithmonë të sakta.
String euro(int cents) => '${cents ~/ 100},${(cents % 100).toString().padLeft(2, '0')} €';

int _cents(Object? v) => ((v as num) * 100).round();

/// Kërkimi nuk varet nga ë/ç dhe shkronjat e mëdha.
String plain(String s) => s.toLowerCase().replaceAll('ë', 'e').replaceAll('ç', 'c').trim();

/// "18 V" dhe "190 mm" mbeten në të njëjtin rresht.
String keepUnits(String s) => s.replaceAllMapped(RegExp(r'(\d) (?=\S{1,3}(\s|$))'), (m) => '${m[1]}\u00A0');

class Category {
  const Category(this.id, this.name, this.icon);
  final String id, name, icon;

  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(j['id'] as String, j['name'] as String, j['icon'] as String? ?? '');
}

class Product {
  const Product({
    required this.id,
    required this.category,
    required this.name,
    required this.cents,
    required this.image,
    required this.description,
    required this.specs,
  });

  final String id, category, name, image, description;
  final int cents;
  final List<(String, String)> specs;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        category: j['category'] as String,
        name: j['name'] as String,
        cents: _cents(j['price']),
        image: j['image'] as String? ?? '',
        description: j['description'] as String? ?? '',
        specs: [
          for (final s in (j['specs'] as List? ?? const []))
            ((s as Map)['name'] as String, s['value'] as String),
        ],
      );
}

class Shop {
  const Shop({required this.phone, required this.feeCents, required this.deliveryNote, required this.pickupAddress});

  final String phone, deliveryNote, pickupAddress;
  final int feeCents;

  String get digits => phone.replaceAll(RegExp(r'\D'), '');

  /// Pa numër telefoni porosia nuk ka ku të shkojë.
  bool get takesOrders => digits.length >= 8;

  factory Shop.fromJson(Map<String, dynamic> j) => Shop(
        phone: j['phone'] as String? ?? '',
        feeCents: _cents(j['deliveryFee'] ?? 0),
        deliveryNote: j['deliveryNote'] as String? ?? '',
        pickupAddress: j['pickupAddress'] as String? ?? '',
      );
}

class Catalog {
  const Catalog({required this.shop, required this.categories, required this.products});

  final Shop shop;
  final List<Category> categories;
  final List<Product> products;

  factory Catalog.fromJson(Map<String, dynamic> j) {
    final c = Catalog(
      shop: Shop.fromJson(j['shop'] as Map<String, dynamic>),
      categories: [for (final x in j['categories'] as List) Category.fromJson(x as Map<String, dynamic>)],
      products: [for (final x in j['products'] as List) Product.fromJson(x as Map<String, dynamic>)],
    );
    if (c.products.isEmpty) throw const FormatException('Katalogu është bosh');
    return c;
  }

  Product? byId(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<Product> search(String query, String? category) => [
        for (final p in products)
          if ((category == null || p.category == category) && plain(p.name).contains(plain(query))) p,
      ];
}

class OrderLine {
  const OrderLine(this.name, this.image, this.cents, this.count);
  final String name, image;
  final int cents, count;

  Map<String, dynamic> toJson() => {'name': name, 'image': image, 'cents': cents, 'count': count};
  factory OrderLine.fromJson(Map<String, dynamic> j) =>
      OrderLine(j['name'] as String, j['image'] as String, j['cents'] as int, j['count'] as int);
}

class Order {
  const Order({
    required this.date,
    required this.lines,
    required this.feeCents,
    required this.pickup,
    required this.name,
    required this.phone,
    required this.address,
  });

  final DateTime date;
  final List<OrderLine> lines;
  final int feeCents;
  final bool pickup;
  final String name, phone, address;

  int get total => lines.fold(feeCents, (a, l) => a + l.cents * l.count);

  String get dateText =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

  /// Mesazhi që i shkon dyqanit.
  String get message => [
        'Porosi nga MegaTools Kosova',
        '',
        for (final l in lines) '${l.count} x ${l.name}: ${euro(l.cents * l.count)}',
        if (feeCents > 0) 'Dërgesa: ${euro(feeCents)}',
        'Gjithsej: ${euro(total)}',
        '',
        'Emri: $name',
        'Telefoni: $phone',
        if (pickup) 'E marr vetë në dyqan' else 'Adresa: $address',
        if (!pickup) 'Pagesa: para në dorë',
      ].join('\n');

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'lines': [for (final l in lines) l.toJson()],
        'fee': feeCents,
        'pickup': pickup,
        'name': name,
        'phone': phone,
        'address': address,
      };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        date: DateTime.parse(j['date'] as String),
        lines: [for (final l in j['lines'] as List) OrderLine.fromJson(l as Map<String, dynamic>)],
        feeCents: j['fee'] as int,
        pickup: j['pickup'] as bool,
        name: j['name'] as String,
        phone: j['phone'] as String,
        address: j['address'] as String,
      );
}
