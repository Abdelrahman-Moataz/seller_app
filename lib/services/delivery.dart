import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/services/store.dart';
import 'package:get/get.dart';

/// The 27 governorates, so a code on an order always shows a name even before
/// the prices have loaded (or when the shop is offline).
const Map<String, List<String>> governorates = <String, List<String>>{
  'cairo': <String>['القاهرة', 'Cairo'],
  'giza': <String>['الجيزة', 'Giza'],
  'qalyubia': <String>['القليوبية', 'Qalyubia'],
  'alexandria': <String>['الإسكندرية', 'Alexandria'],
  'dakahlia': <String>['الدقهلية', 'Dakahlia'],
  'gharbia': <String>['الغربية', 'Gharbia'],
  'menofia': <String>['المنوفية', 'Menofia'],
  'sharqia': <String>['الشرقية', 'Sharqia'],
  'beheira': <String>['البحيرة', 'Beheira'],
  'kafr_el_sheikh': <String>['كفر الشيخ', 'Kafr El Sheikh'],
  'damietta': <String>['دمياط', 'Damietta'],
  'port_said': <String>['بورسعيد', 'Port Said'],
  'ismailia': <String>['الإسماعيلية', 'Ismailia'],
  'suez': <String>['السويس', 'Suez'],
  'fayoum': <String>['الفيوم', 'Fayoum'],
  'beni_suef': <String>['بني سويف', 'Beni Suef'],
  'minya': <String>['المنيا', 'Minya'],
  'assiut': <String>['أسيوط', 'Assiut'],
  'sohag': <String>['سوهاج', 'Sohag'],
  'qena': <String>['قنا', 'Qena'],
  'luxor': <String>['الأقصر', 'Luxor'],
  'aswan': <String>['أسوان', 'Aswan'],
  'red_sea': <String>['البحر الأحمر', 'Red Sea'],
  'new_valley': <String>['الوادي الجديد', 'New Valley'],
  'matrouh': <String>['مطروح', 'Matrouh'],
  'north_sinai': <String>['شمال سيناء', 'North Sinai'],
  'south_sinai': <String>['جنوب سيناء', 'South Sinai'],
};

bool _arabic() {
  final String? code = Get.locale?.languageCode;
  return code != 'en';
}

/// The name of a governorate code in the language the app is running in.
/// Unknown codes come back as they are, so a new row never shows as blank.
String governorateLabel(String? code) {
  final String key = (code ?? '').trim();
  if (key.isEmpty) return '';
  final List<String>? names = governorates[key];
  if (names == null) return key;
  return _arabic() ? names[0] : names[1];
}

/// One governorate and what the shop charges to deliver there.
class DeliveryZone {
  const DeliveryZone({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.fee,
    required this.etaDays,
    required this.active,
  });

  final String code;
  final String nameAr;
  final String nameEn;
  final double fee;
  final int etaDays;
  final bool active;

  String get name {
    if (_arabic()) return nameAr.isEmpty ? nameEn : nameAr;
    return nameEn.isEmpty ? nameAr : nameEn;
  }

  String get feeLabel => money(fee);

  static DeliveryZone? fromRow(Map<String, dynamic> row) {
    final String code = '${row['code'] ?? ''}';
    if (code.isEmpty) return null;
    final List<String> known = governorates[code] ?? <String>['', ''];
    final String ar = '${row['name_ar'] ?? ''}';
    final String en = '${row['name_en'] ?? ''}';
    return DeliveryZone(
      code: code,
      nameAr: ar.isEmpty ? known[0] : ar,
      nameEn: en.isEmpty ? known[1] : en,
      fee: moneyValue(row['fee']).toDouble(),
      etaDays: int.tryParse('${row['eta_days'] ?? 0}') ?? 0,
      active: row['active'] != false,
    );
  }
}

/// The prices the shop set, loaded from the database. Nothing here is
/// hardcoded: the table is the source and the shop edits it.
class Delivery {
  static List<DeliveryZone> zones = <DeliveryZone>[];

  static Future<List<DeliveryZone>> load() async {
    final List<Map<String, dynamic>> rows = await Store.deliveryZones();
    zones = rows
        .map(DeliveryZone.fromRow)
        .whereType<DeliveryZone>()
        .toList(growable: false);
    return zones;
  }

  static DeliveryZone? byCode(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final DeliveryZone z in zones) {
      if (z.code == code) return z;
    }
    return null;
  }
}
