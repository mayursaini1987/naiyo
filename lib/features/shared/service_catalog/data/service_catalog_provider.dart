import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/shared/service_catalog/data/models/service_catalog.dart';

abstract interface class ServiceCatalogProvider {
  Future<Result<ServiceCatalog>> getServiceCatalog();
}
