export 'src/models/kartora_models.dart';
export 'src/services/api_client.dart';
export 'src/theme/kartora_theme.dart';
export 'src/widgets/kartora_osm_map.dart';
export 'src/widgets/kartora_surfaces.dart';

String formatCurrency(int amount) => 'Rs. $amount';

String assetPathForKey(String imageKey) {
  final safe = imageKey.trim().isEmpty ? 'avocado' : imageKey.trim();
  if (safe.startsWith('assets/')) return safe;
  return 'assets/images/$safe.jpg';
}
