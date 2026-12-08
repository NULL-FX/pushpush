import 'package:flutter/material.dart';

/// 车型品牌信息：显示名、缩写、品牌色，以及内置 logo 资源。
class CarBrand {
  const CarBrand({
    required this.name,
    required this.code,
    required this.color,
    this.asset,
  });

  final String name;
  final String code;
  final Color color;

  /// 内置品牌 logo 资源路径（`assets/brand_logos/*.png`，离线可用）。
  final String? asset;
}

const _brandCadillac =
    CarBrand(name: 'Cadillac', code: 'CAD', color: Color(0xFFB49A55), asset: 'assets/brand_logos/cadillac.png');
const _brandMclaren =
    CarBrand(name: 'McLaren', code: 'MCL', color: Color(0xFFFF8000), asset: 'assets/brand_logos/mclaren.png');
const _brandFerrari =
    CarBrand(name: 'Ferrari', code: 'FER', color: Color(0xFFE2231A), asset: 'assets/brand_logos/ferrari.png');
const _brandPorsche =
    CarBrand(name: 'Porsche', code: 'POR', color: Color(0xFFD5001C), asset: 'assets/brand_logos/porsche.png');
const _brandBmw =
    CarBrand(name: 'BMW', code: 'BMW', color: Color(0xFF1C69D4), asset: 'assets/brand_logos/bmw.png');
const _brandMercedes =
    CarBrand(name: 'Mercedes-AMG', code: 'MER', color: Color(0xFF00A19B), asset: 'assets/brand_logos/mercedes.png');
const _brandAudi =
    CarBrand(name: 'Audi', code: 'AUD', color: Color(0xFFBB0A30), asset: 'assets/brand_logos/audi.png');
const _brandAston =
    CarBrand(name: 'Aston Martin', code: 'AST', color: Color(0xFF00665E), asset: 'assets/brand_logos/astonmartin.png');
const _brandCorvette =
    CarBrand(name: 'Corvette', code: 'COR', color: Color(0xFFC8102E), asset: 'assets/brand_logos/chevrolet.png');
const _brandLamborghini =
    CarBrand(name: 'Lamborghini', code: 'LAM', color: Color(0xFFDDB321), asset: 'assets/brand_logos/lamborghini.png');
const _brandLexus = CarBrand(name: 'Lexus', code: 'LEX', color: Color(0xFF3A3A3A));
const _brandGinetta = CarBrand(name: 'Ginetta', code: 'GIN', color: Color(0xFF0B3D91));
const _brandOreca = CarBrand(name: 'Oreca', code: 'ORE', color: Color(0xFFE4002B));
const _brandAdess = CarBrand(name: 'Adess', code: 'ADE', color: Color(0xFF0072CE));
const _brandDuqueine = CarBrand(name: 'Duqueine', code: 'DUQ', color: Color(0xFF2E5EAA));
const _brandLynk = CarBrand(name: 'Lynk & Co', code: 'LYN', color: Color(0xFF005BAC));
const _brandXiaomi =
    CarBrand(name: 'Xiaomi', code: 'XIA', color: Color(0xFFFF6900), asset: 'assets/brand_logos/xiaomi.png');
const _brandGeely = CarBrand(name: 'Geely', code: 'GEE', color: Color(0xFF0A5CAA));
const _brandLixiang = CarBrand(name: 'Li Auto', code: 'LIX', color: Color(0xFF00A9A5));
const _brandYangwang = CarBrand(name: 'Yangwang', code: 'YAN', color: Color(0xFF9C9C9C));
const _brandLotus = CarBrand(name: 'Lotus', code: 'LOT', color: Color(0xFFD4AF37));
const _brandFord =
    CarBrand(name: 'Ford', code: 'FOR', color: Color(0xFF003478), asset: 'assets/brand_logos/ford.png');
const _brandAlpine = CarBrand(name: 'Alpine', code: 'ALP', color: Color(0xFF1A44AF));
const _brandPeugeot =
    CarBrand(name: 'Peugeot', code: 'PEU', color: Color(0xFF0066A1), asset: 'assets/brand_logos/peugeot.png');
const _brandToyota =
    CarBrand(name: 'Toyota', code: 'TOY', color: Color(0xFFEB0A1E), asset: 'assets/brand_logos/toyota.png');
const _brandIsotta = CarBrand(name: 'Isotta Fraschini', code: 'ISO', color: Color(0xFF1B2A4A));
const _brandF1 = CarBrand(name: 'Formula 1', code: 'F1', color: Color(0xFFE10600));
const _brandUnknown = CarBrand(name: '其他', code: 'CAR', color: Color(0xFF5A6672));

/// LMU 全部车型 → 品牌。
///
/// LMU 的车辆资源打包在 `.mas` 内无独立图片，这里把车型与内置品牌 logo 匹配，
/// 新增车型只要车型名包含品牌关键词即可自动归类。
const Map<String, String> lmuCarBrandNames = {
  'McLaren 720S LMGT3 Evo': 'McLaren',
  'Ginetta G61-LT-P325 Evo': 'Ginetta',
  'ADESS AD25 LMP3': 'Adess',
  'Duqueine D09 P3': 'Duqueine',
  'Oreca 07': 'Oreca',
  'Porsche 911 RSR-19': 'Porsche',
  'Porsche 911 GT3 R LMGT3': 'Porsche',
  'Porsche 963': 'Porsche',
  'Porsche 718 Cayman GT4': 'Porsche',
  'Ferrari 296 LMGT3 Evo': 'Ferrari',
  'Ferrari 488 GTE EVO': 'Ferrari',
  'Ferrari 488 GT3': 'Ferrari',
  'Ferrari 499P': 'Ferrari',
  'Mercedes-AMG LMGT3': 'Mercedes-AMG',
  'Aston Martin Vantage AMR': 'Aston Martin',
  'Aston Martin Vantage GT3': 'Aston Martin',
  'Aston Martin Valkyrie AMR-LMH': 'Aston Martin',
  'BMW M Hybrid V8': 'BMW',
  'BMW M4 LMGT3': 'BMW',
  'Cadillac V-Series.R': 'Cadillac',
  'Corvette C8.R GTE': 'Corvette',
  'Corvette Z06 GT3.R': 'Corvette',
  'Lamborghini Huracan LMGT3 Evo2': 'Lamborghini',
  'Lamborghini SC63': 'Lamborghini',
  'Lexus RCF LMGT3': 'Lexus',
  'Ford Mustang LMGT3': 'Ford',
  'Alpine A424': 'Alpine',
  'Peugeot 9X8': 'Peugeot',
  'Toyota GR010': 'Toyota',
  'Isotta Fraschini Tipo6': 'Isotta Fraschini',
};

/// 按车型名匹配品牌。
CarBrand brandOfCar(String carName) {
  final n = carName.toLowerCase();
  final lmuBrand = lmuCarBrandNames[carName.trim()];
  if (lmuBrand != null) return brandByName(lmuBrand);
  if (n.contains('cadillac') ||
      n.contains('ct5v') ||
      n.contains('cs5v') ||
      n.contains('v-series')) {
    return _brandCadillac;
  }
  if (n.contains('mclaren') || n.contains('720s') || n.contains('p1')) {
    return _brandMclaren;
  }
  if (n.contains('ferrari') ||
      n.contains('499p') ||
      n.contains('488') ||
      n.contains('296') ||
      n.contains('daytona')) {
    return _brandFerrari;
  }
  if (n.contains('porsche') ||
      n.contains('992') ||
      n.contains('911') ||
      n.contains('718') ||
      n.contains('rsr')) {
    return _brandPorsche;
  }
  if (n.contains('bmw') ||
      n.contains('m340i') ||
      n.contains('z4') ||
      n.contains('m4') ||
      n.contains('m hybrid')) {
    return _brandBmw;
  }
  if (n.contains('mercedes') ||
      n.contains('amg') ||
      n.contains('e63s') ||
      n.contains('s650') ||
      n.contains('w222')) {
    return _brandMercedes;
  }
  if (n.contains('audi') || n.contains('rs7') || n.contains('r8 ')) {
    return _brandAudi;
  }
  if (n.contains('aston') || n.contains('valkyrie')) return _brandAston;
  if (n.contains('corvette') || n.contains('c8.r') || n.contains('z06')) {
    return _brandCorvette;
  }
  if (n.contains('lamborghini') ||
      n.contains('huracan') ||
      n.contains('sc63')) {
    return _brandLamborghini;
  }
  if (n.contains('lexus') || n.contains('rcf')) return _brandLexus;
  if (n.contains('ginetta') || n.contains('g61')) return _brandGinetta;
  if (n.contains('oreca')) return _brandOreca;
  if (n.contains('adess') || n.contains('ad25')) return _brandAdess;
  if (n.contains('duqueine') || n.contains('d09')) return _brandDuqueine;
  if (n.contains('lynk')) return _brandLynk;
  if (n.contains('xiaomi') || n.contains('su7')) return _brandXiaomi;
  if (n.contains('geely') || n.contains('dihao')) return _brandGeely;
  if (n.contains('lixiang') || n.contains(' l9')) return _brandLixiang;
  if (n.contains('yangwang') || n.contains('ultimate9')) return _brandYangwang;
  if (n.contains('lotus') || n.contains('eletre') || n.contains('emeya')) {
    return _brandLotus;
  }
  if (n.contains('ford') || n.contains('mustang')) return _brandFord;
  if (n.contains('alpine') || n.contains('a424')) return _brandAlpine;
  if (n.contains('peugeot') || n.contains('9x8')) return _brandPeugeot;
  if (n.contains('toyota') || n.contains('gr010')) return _brandToyota;
  if (n.contains('isotta')) return _brandIsotta;
  if (n.contains('formula1') ||
      n.contains('f1 2026') ||
      n.contains('sf26') ||
      n.contains('rb22') ||
      n.contains('w17') ||
      n.contains('cad26')) {
    return _brandF1;
  }
  return _brandUnknown;
}

/// 按品牌显示名取品牌信息（用于 LMU 车型表匹配）。
CarBrand brandByName(String name) => switch (name) {
  'Cadillac' => _brandCadillac,
  'McLaren' => _brandMclaren,
  'Ferrari' => _brandFerrari,
  'Porsche' => _brandPorsche,
  'BMW' => _brandBmw,
  'Mercedes-AMG' => _brandMercedes,
  'Audi' => _brandAudi,
  'Aston Martin' => _brandAston,
  'Corvette' => _brandCorvette,
  'Lamborghini' => _brandLamborghini,
  'Lexus' => _brandLexus,
  'Ginetta' => _brandGinetta,
  'Oreca' => _brandOreca,
  'Adess' => _brandAdess,
  'Duqueine' => _brandDuqueine,
  'Lynk & Co' => _brandLynk,
  'Xiaomi' => _brandXiaomi,
  'Geely' => _brandGeely,
  'Li Auto' => _brandLixiang,
  'Yangwang' => _brandYangwang,
  'Lotus' => _brandLotus,
  'Ford' => _brandFord,
  'Alpine' => _brandAlpine,
  'Peugeot' => _brandPeugeot,
  'Toyota' => _brandToyota,
  'Isotta Fraschini' => _brandIsotta,
  'Formula 1' => _brandF1,
  _ => _brandUnknown,
};
