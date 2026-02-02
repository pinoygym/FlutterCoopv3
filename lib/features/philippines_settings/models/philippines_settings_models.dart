class Region {
  final String code;
  final String name;
  final String regionName;

  const Region({
    required this.code,
    required this.name,
    required this.regionName,
  });

  factory Region.fromJson(Map<String, dynamic> json) {
    return Region(
      code: json['code'] as String,
      name: json['name'] as String,
      regionName: json['regionName'] as String,
    );
  }
}

class Province {
  final String code;
  final String name;
  final String regionCode;

  const Province({
    required this.code,
    required this.name,
    required this.regionCode,
  });

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      code: json['code'] as String,
      name: json['name'] as String,
      regionCode: json['regionCode'] as String,
    );
  }
}

class City {
  final String code;
  final String name;
  final String provinceCode;
  final String regionCode;

  const City({
    required this.code,
    required this.name,
    required this.provinceCode,
    required this.regionCode,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      code: json['code'] as String,
      name: json['name'] as String,
      provinceCode: json['provinceCode'] as String,
      regionCode: json['regionCode'] as String,
    );
  }
}

class Barangay {
  final String code;
  final String name;
  final String cityCode;

  const Barangay({
    required this.code,
    required this.name,
    required this.cityCode,
  });

  factory Barangay.fromJson(Map<String, dynamic> json) {
    return Barangay(
      code: json['code'] as String,
      name: json['name'] as String,
      cityCode: json['cityCode'] as String,
    );
  }
}
