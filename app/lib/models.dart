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
    this.oldCents,
    this.isNew = false,
    this.photos = const [],
    this.hidden = false,
  });

  final String id, category, name, image, description;
  final int cents;
  final List<(String, String)> specs;

  /// Çmimi para zbritjes; null kur nuk ka zbritje.
  final int? oldCents;
  final bool isNew;

  /// Të gjitha fotot; e para është edhe `image`.
  final List<String> photos;

  /// I fshehur nga blerësit, i dukshëm te admini.
  final bool hidden;

  int get regularCents => oldCents ?? cents;
  bool get hasPhoto => image.startsWith('https://');

  int? get discount => oldCents == null ? null : ((1 - cents / oldCents!) * 100).round();

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        oldCents: j['oldPrice'] is num && (j['oldPrice'] as num) > (j['price'] as num) ? _cents(j['oldPrice']) : null,
        isNew: j['new'] == true,
        hidden: j['hidden'] == true,
        photos: [for (final x in (j['images'] as List? ?? [j['image'] ?? ''])) x as String],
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

class PromoBanner {
  const PromoBanner(this.title, this.text, this.button, this.image, this.category);
  final String title, text, button, image, category;

  factory PromoBanner.fromJson(Map<String, dynamic> j) => PromoBanner(
        j['title'] as String,
        j['text'] as String? ?? '',
        j['button'] as String? ?? 'Shiko',
        j['image'] as String? ?? '',
        j['category'] as String? ?? '',
      );
}

enum SortBy {
  shop('Sipas dyqanit'),
  cheap('Më të lirat'),
  expensive('Më të shtrenjtat'),
  name('Sipas emrit');

  const SortBy(this.label);
  final String label;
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
  const Catalog({required this.shop, required this.categories, required this.products, this.banners = const []});

  final Shop shop;
  final List<Category> categories;
  final List<Product> products;
  final List<PromoBanner> banners;

  factory Catalog.fromJson(Map<String, dynamic> j) {
    final c = Catalog(
      shop: Shop.fromJson(j['shop'] as Map<String, dynamic>),
      categories: [for (final x in j['categories'] as List) Category.fromJson(x as Map<String, dynamic>)],
      banners: [for (final x in (j['banners'] as List? ?? const [])) PromoBanner.fromJson(x as Map<String, dynamic>)],
      products: [for (final x in j['products'] as List) Product.fromJson(x as Map<String, dynamic>)]..removeWhere((p) => p.hidden),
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

  List<Product> get onSale => [
        for (final p in products)
          if (p.oldCents != null) p,
      ];

  List<Product> inCategory(String id) => [
        for (final p in products)
          if (p.category == id) p,
      ];

  List<Product> search(String query, String? category, [SortBy sort = SortBy.shop]) {
    final hits = [
      for (final p in products)
        if ((category == null || p.category == category) && plain(p.name).contains(plain(query))) p,
    ];
    switch (sort) {
      case SortBy.shop:
        break;
      case SortBy.cheap:
        hits.sort((a, b) => a.cents.compareTo(b.cents));
      case SortBy.expensive:
        hits.sort((a, b) => b.cents.compareTo(a.cents));
      case SortBy.name:
        hits.sort((a, b) => plain(a.name).compareTo(plain(b.name)));
    }
    return hits;
  }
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
        'Porosi nga MegaTools',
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
