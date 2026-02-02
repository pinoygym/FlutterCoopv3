const PHILIPPINES_REGIONS = [
  {'code': '01', 'name': 'Region I', 'regionName': 'Ilocos Region'},
  {'code': '02', 'name': 'Region II', 'regionName': 'Cagayan Valley'},
  {'code': '03', 'name': 'Region III', 'regionName': 'Central Luzon'},
  {'code': '04', 'name': 'Region IV-A', 'regionName': 'CALABARZON'},
  {'code': '41', 'name': 'Region IV-B', 'regionName': 'MIMAROPA'},
  {'code': '05', 'name': 'Region V', 'regionName': 'Bicol Region'},
  {'code': '06', 'name': 'Region VI', 'regionName': 'Western Visayas'},
  {'code': '07', 'name': 'Region VII', 'regionName': 'Central Visayas'},
  {'code': '08', 'name': 'Region VIII', 'regionName': 'Eastern Visayas'},
  {'code': '09', 'name': 'Region IX', 'regionName': 'Zamboanga Peninsula'},
  {'code': '10', 'name': 'Region X', 'regionName': 'Northern Mindanao'},
  {'code': '11', 'name': 'Region XI', 'regionName': 'Davao Region'},
  {'code': '12', 'name': 'Region XII', 'regionName': 'SOCCSKSARGEN'},
  {'code': '13', 'name': 'Region XIII', 'regionName': 'Caraga'},
  {'code': '14', 'name': 'NCR', 'regionName': 'National Capital Region'},
  {
    'code': '15',
    'name': 'CAR',
    'regionName': 'Cordillera Administrative Region',
  },
  {
    'code': '16',
    'name': 'BARMM',
    'regionName': 'Bangsamoro Autonomous Region in Muslim Mindanao',
  },
];

const PHILIPPINES_PROVINCES = [
  // Region VII - Central Visayas
  {'code': '0712', 'regionCode': '07', 'name': 'Bohol'},
  {'code': '0722', 'regionCode': '07', 'name': 'Cebu'},
  {'code': '0746', 'regionCode': '07', 'name': 'Negros Oriental'},
  {'code': '0761', 'regionCode': '07', 'name': 'Siquijor'},
  // Region VI - Western Visayas
  {'code': '0604', 'regionCode': '06', 'name': 'Aklan'},
  {'code': '0606', 'regionCode': '06', 'name': 'Antique'},
  {'code': '0619', 'regionCode': '06', 'name': 'Capiz'},
  {'code': '0630', 'regionCode': '06', 'name': 'Guimaras'},
  {'code': '0645', 'regionCode': '06', 'name': 'Iloilo'},
  {'code': '0645', 'regionCode': '06', 'name': 'Negros Occidental'},
  // NCR
  {'code': '1474', 'regionCode': '14', 'name': 'Metro Manila'},
];

const PHILIPPINES_CITIES = [
  // Cebu
  {
    'code': '072217',
    'provinceCode': '0722',
    'regionCode': '07',
    'name': 'City of Cebu',
  },
  {
    'code': '072226',
    'provinceCode': '0722',
    'regionCode': '07',
    'name': 'City of Lapu-Lapu',
  },
  {
    'code': '072230',
    'provinceCode': '0722',
    'regionCode': '07',
    'name': 'City of Mandaue',
  },
  {
    'code': '072244',
    'provinceCode': '0722',
    'regionCode': '07',
    'name': 'City of Talisay',
  },
  // Iloilo
  {
    'code': '063022',
    'provinceCode': '0645',
    'regionCode': '06',
    'name': 'City of Iloilo',
  },
  // Metro Manila
  {
    'code': '147401',
    'provinceCode': '1474',
    'regionCode': '14',
    'name': 'City of Manila',
  },
  {
    'code': '147402',
    'provinceCode': '1474',
    'regionCode': '14',
    'name': 'Quezon City',
  },
  {
    'code': '147403',
    'provinceCode': '1474',
    'regionCode': '14',
    'name': 'City of Makati',
  },
];

const PHILIPPINES_BARANGAYS = [
  // City of Cebu
  {'code': '072217001', 'cityCode': '072217', 'name': 'Adlaon'},
  {'code': '072217002', 'cityCode': '072217', 'name': 'Agsungot'},
  {'code': '072217003', 'cityCode': '072217', 'name': 'Apas'},
  {'code': '072217004', 'cityCode': '072217', 'name': 'Babag'},
  {'code': '072217005', 'cityCode': '072217', 'name': 'Banilad'},
  {'code': '072217006', 'cityCode': '072217', 'name': 'Basak San Nicolas'},
  {'code': '072217007', 'cityCode': '072217', 'name': 'Basak Pardo'},
  {'code': '072217008', 'cityCode': '072217', 'name': 'Binaliw'},
  {'code': '072217009', 'cityCode': '072217', 'name': 'Bonbon'},
  {'code': '072217010', 'cityCode': '072217', 'name': 'Budla-an'},
  // Quezon City
  {'code': '147402001', 'cityCode': '147402', 'name': 'Alicia'},
  {'code': '147402002', 'cityCode': '147402', 'name': 'Amihan'},
  {'code': '147402003', 'cityCode': '147402', 'name': 'Apolonio Samson'},
  {'code': '147402004', 'cityCode': '147402', 'name': 'Baesa'},
  {'code': '147402005', 'cityCode': '147402', 'name': 'Bagong Pag-asa'},
];
