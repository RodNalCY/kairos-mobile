/// Codificador local de Geohash para transformar coordenadas GPS en zonas
/// difusas en el cliente antes de enviarlas al servidor (Privacidad por Diseño).
abstract final class GeohashEncoder {
  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  static String encode(
    double latitude,
    double longitude, {
    int precision = 6,
  }) {
    assert(precision >= 1 && precision <= 12);
    assert(latitude >= -90.0 && latitude <= 90.0);
    assert(longitude >= -180.0 && longitude <= 180.0);

    var minLat = -90.0;
    var maxLat = 90.0;
    var minLon = -180.0;
    var maxLon = 180.0;

    var isLongitude = true;
    var bit = 0;
    var charIndex = 0;
    final buffer = StringBuffer();

    while (buffer.length < precision) {
      if (isLongitude) {
        final mid = (minLon + maxLon) / 2;
        if (longitude >= mid) {
          charIndex = (charIndex << 1) | 1;
          minLon = mid;
        } else {
          charIndex = charIndex << 1;
          maxLon = mid;
        }
      } else {
        final mid = (minLat + maxLat) / 2;
        if (latitude >= mid) {
          charIndex = (charIndex << 1) | 1;
          minLat = mid;
        } else {
          charIndex = charIndex << 1;
          maxLat = mid;
        }
      }

      isLongitude = !isLongitude;
      bit++;

      if (bit == 5) {
        buffer.write(_base32[charIndex]);
        bit = 0;
        charIndex = 0;
      }
    }

    return buffer.toString();
  }
}
