import '../models/philippines_settings_models.dart';
import '../data/philippines_data.dart';

class PhilippinesSettingsService {
  List<Region> getRegions() {
    return PHILIPPINES_REGIONS.map((json) => Region.fromJson(json)).toList();
  }

  List<Province> getProvinces(String regionCode) {
    return PHILIPPINES_PROVINCES
        .where((json) => json['regionCode'] == regionCode)
        .map((json) => Province.fromJson(json))
        .toList();
  }

  List<City> getCities(String provinceCode) {
    return PHILIPPINES_CITIES
        .where((json) => json['provinceCode'] == provinceCode)
        .map((json) => City.fromJson(json))
        .toList();
  }

  List<Barangay> getBarangays(String cityCode) {
    return PHILIPPINES_BARANGAYS
        .where((json) => json['cityCode'] == cityCode)
        .map((json) => Barangay.fromJson(json))
        .toList();
  }
}
