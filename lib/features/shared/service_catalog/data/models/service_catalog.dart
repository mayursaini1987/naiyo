class ServiceCatalog {
  const ServiceCatalog({
    required this.market,
    required this.currency,
    required this.schemaVersion,
    required this.categories,
  });

  final String market;
  final String currency;
  final String schemaVersion;
  final List<ServiceCatalogCategory> categories;

  factory ServiceCatalog.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['categories'];
    return ServiceCatalog(
      market: json['market']?.toString() ?? 'IN',
      currency: json['currency']?.toString() ?? 'INR',
      schemaVersion: json['schemaVersion']?.toString() ?? '1.0.0',
      categories: rawCategories is List
          ? rawCategories
                .whereType<Map>()
                .map(
                  (row) => ServiceCatalogCategory.fromJson(
                    Map<String, dynamic>.from(row),
                  ),
                )
                .toList(growable: false)
          : const <ServiceCatalogCategory>[],
    );
  }

  factory ServiceCatalog.fromNames(List<String> names) => ServiceCatalog(
    market: 'IN',
    currency: 'INR',
    schemaVersion: '1.0.0',
    categories: [
      ServiceCatalogCategory(
        id: 'offline_catalog',
        name: 'Popular services',
        subcategories: [
          ServiceCatalogSubcategory(
            id: 'offline_services',
            name: 'Services',
            services: names
                .asMap()
                .entries
                .map(
                  (entry) => ServiceCatalogItem(
                    id: 'offline_${entry.key}',
                    name: entry.value,
                    genderTarget: 'unisex',
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    ],
  );
}

class ServiceCatalogCategory {
  const ServiceCatalogCategory({
    required this.id,
    required this.name,
    required this.subcategories,
  });

  final String id;
  final String name;
  final List<ServiceCatalogSubcategory> subcategories;

  factory ServiceCatalogCategory.fromJson(Map<String, dynamic> json) {
    final rawSubcategories = json['subcategories'];
    return ServiceCatalogCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      subcategories: rawSubcategories is List
          ? rawSubcategories
                .whereType<Map>()
                .map(
                  (row) => ServiceCatalogSubcategory.fromJson(
                    Map<String, dynamic>.from(row),
                  ),
                )
                .toList(growable: false)
          : const <ServiceCatalogSubcategory>[],
    );
  }
}

class ServiceCatalogSubcategory {
  const ServiceCatalogSubcategory({
    required this.id,
    required this.name,
    required this.services,
  });

  final String id;
  final String name;
  final List<ServiceCatalogItem> services;

  factory ServiceCatalogSubcategory.fromJson(Map<String, dynamic> json) {
    final rawServices = json['services'];
    return ServiceCatalogSubcategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      services: rawServices is List
          ? rawServices
                .whereType<Map>()
                .map(
                  (row) => ServiceCatalogItem.fromJson(
                    Map<String, dynamic>.from(row),
                  ),
                )
                .toList(growable: false)
          : const <ServiceCatalogItem>[],
    );
  }
}

class ServiceCatalogItem {
  const ServiceCatalogItem({
    required this.id,
    required this.name,
    required this.genderTarget,
  });

  final String id;
  final String name;
  final String genderTarget;

  factory ServiceCatalogItem.fromJson(Map<String, dynamic> json) =>
      ServiceCatalogItem(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        genderTarget: json['genderTarget']?.toString() ?? 'unisex',
      );
}
