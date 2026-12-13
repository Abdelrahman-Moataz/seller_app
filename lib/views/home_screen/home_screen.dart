import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/controllers/home_controller.dart';
import 'package:emart_seller/services/money.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/views/product_screen/product_details.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';
import 'package:emart_seller/widgets/stat_card.dart';
import 'package:intl/intl.dart' as intl;
import 'package:emart_seller/services/dates.dart';

/// The dashboard. [HomeScreen] subscribes to the store's documents;
/// [DashboardBody] draws them, so the layout can also be rendered with sample
/// data for previews.
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Built once: a stream created inside build() is resubscribed on every
  // frame, so the dashboard never settles and sits on a spinner.
  String? _uid;
  Stream<List<Map<String, dynamic>>>? _products;
  Stream<List<Map<String, dynamic>>>? _orders;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    final String? uid = StoreApi.uid();
    if (uid == _uid && _products != null) return;
    _uid = uid;
    _products = uid == null ? null : StoreApi.products(uid);
    _orders = uid == null ? null : StoreApi.orders(uid);
  }

  @override
  Widget build(BuildContext context) {
    if (_uid == null) {
      return Scaffold(body: Center(child: Text(tr('Sign in first'))));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _products,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const ListSkeleton(rows: 6);
          return StreamBuilder<List<Map<String, dynamic>>>(
            stream: _orders,
            builder: (context, orderSnapshot) {
              return StreamBuilder<List<Map<String, dynamic>>>(
                stream: StoreApi.reviews(_uid!),
                builder: (context, reviewSnapshot) {
                  return DashboardBody(
                    products: snapshot.data ?? const [],
                    orders: orderSnapshot.data ?? const [],
                    reviews: reviewSnapshot.data ?? const [],
                    shopName: Get.find<HomeController>().userName,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class DashboardBody extends StatelessWidget {
  const DashboardBody({
    Key? key,
    required this.products,
    required this.orders,
    this.reviews = const <Map<String, dynamic>>[],
    this.shopName = '',
    this.interactive = true,
    this.now,
  }) : super(key: key);

  final List<Map<String, dynamic>> products;
  final List<Map<String, dynamic>> orders;

  /// The reviews of this vendor's products. The average is what the shopper
  /// stars actually say; the old p_rating field is only a fallback.
  final List<Map<String, dynamic>> reviews;
  final String shopName;
  final bool interactive;

  /// The reference date for the seven-day chart. Fixed by previews and golden
  /// tests so the picture does not change from one day to the next.
  final DateTime? now;

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse("${value ?? ''}") ?? 0;
  }

  static DateTime? _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final delivered = orders.where((o) => o['order_delivered'] == true).toList();
    final sales = delivered.fold<int>(0, (sum, o) => sum + _asInt(o['total_amount']));
    final double? reviewAverage = averageOfReviews(reviews);
    final ratings = products.map((p) => ratingOf(p)).whereType<double>().toList();
    final rating = reviewAverage != null
        ? reviewAverage.toStringAsFixed(1)
        : ratings.isEmpty
            ? '-'
            : (ratings.reduce((a, b) => a + b) / ratings.length).toStringAsFixed(1);
    final newOrders = orders
        .where((o) => o['order_placed'] == true && o['order_confirmed'] != true)
        .length;
    final popular = products.where((p) => wishCountOf(p) > 0).toList()
      ..sort((a, b) => wishCountOf(b).compareTo(wishCountOf(a)));

    // Sales per day for the last seven days, oldest first.
    final DateTime now = this.now ?? DateTime.now();
    final List<double> daySales = List<double>.filled(7, 0);
    final List<String> dayLabels = List<String>.generate(
      7,
      (i) => formatWeekdayShort(now.subtract(Duration(days: 6 - i))),
    );
    for (final Map<String, dynamic> o in orders) {
      final DateTime? when = _date(o['order_date']);
      if (when == null) continue;
      final int diff = now.difference(DateTime(when.year, when.month, when.day)).inDays;
      if (diff < 0 || diff > 6) continue;
      daySales[6 - diff] += _asInt(o['total_amount']).toDouble();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      physics: const BouncingScrollPhysics(),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shopName.isEmpty ? tr('DashBoard') : shopName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B1B2F),
                    ),
                  ),
                  2.heightBox,
                  Text(
                    formatLongDate(now),
                    style: TextStyle(fontSize: 12, color: fontGrey),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: newOrders > 0 ? const Color(0xFFFFF1D6) : const Color(0xFFE9EAF2),
                borderRadius: const BorderRadius.all(Radius.circular(99)),
              ),
              child: Row(
                children: [
                  Icon(
                    newOrders > 0 ? Icons.bolt_rounded : Icons.check_circle_outline,
                    size: 16,
                    color: newOrders > 0 ? const Color(0xFFB26A00) : fontGrey,
                  ),
                  4.widthBox,
                  Text(
                    newOrders > 0 ? '$newOrders ${tr("New orders")}' : tr('All caught up'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: newOrders > 0 ? const Color(0xFFB26A00) : fontGrey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        14.heightBox,
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: tr('Products'),
                value: '${products.length}',
                numericValue: products.length,
                icon: Icons.inventory_2_rounded,
                color: brandColor,
                onTap: interactive
                    ? () => Get.to(() => const ProductsScreenShortcut())
                    : null,
              ),
            ),
            12.widthBox,
            Expanded(
              child: StatCard(
                label: tr('Orders'),
                value: '${orders.length}',
                numericValue: orders.length,
                icon: Icons.receipt_long_rounded,
                color: brandDark,
              ),
            ),
          ],
        ),
        12.heightBox,
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: tr('Total Sales'),
                value: money(sales),
                numericValue: sales,
                suffix: '',
                icon: Icons.payments_rounded,
                color: brandColor,
              ),
            ),
            12.widthBox,
            Expanded(
              child: StatCard(
                label: tr('Rating'),
                value: rating,
                icon: Icons.star_rounded,
                color: brandDark,
              ),
            ),
          ],
        ),
        18.heightBox,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Sales, last 7 days'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              4.heightBox,
              Text(
                money(daySales.fold<double>(0, (a, b) => a + b).round()),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3F3D9E),
                ),
              ),
              12.heightBox,
              MiniBarChart(values: daySales, labels: dayLabels),
            ],
          ),
        ),
        18.heightBox,
        Row(
          children: [
            Text(
              tr('Popular Products'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text('${popular.length}',
                style: TextStyle(fontSize: 12, color: fontGrey)),
          ],
        ),
        10.heightBox,
        if (popular.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: Center(
              child: Text(tr("No wishlisted products yet"),
                  style: TextStyle(color: fontGrey, fontSize: 13)),
            ),
          )
        else
          ...List.generate(popular.length, (index) {
            final Map<String, dynamic> p = popular[index];
            return GestureDetector(
              onTap: interactive
                  ? () => Get.to(() => ProductDetails(data: p))
                  : null,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(12)),
                      child: productImage(p, width: 56, height: 56),
                    ),
                    12.widthBox,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p['p_name'] ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          2.heightBox,
                          Text(
                            money(p['p_price']),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0E7C66),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFDE8EC),
                        borderRadius: BorderRadius.all(Radius.circular(99)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.favorite_rounded,
                              size: 13, color: Color(0xFFD6335C)),
                          3.widthBox,
                          Text('${wishCountOf(p)}',
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFD6335C))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

/// Placeholder destination for the products card.
class ProductsScreenShortcut extends StatelessWidget {
  const ProductsScreenShortcut({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Products'))),
      body: Center(child: Text(tr('Open the products tab'))),
    );
  }
}
