import 'package:emart_seller/const/const.dart';

/// One short sentence under the fields, with a small icon, in the error colour.
/// Draws nothing when there is no error. The row follows the reading direction
/// so it reads correctly in Arabic and in English.
class AuthErrorBanner extends StatelessWidget {
  final String? message;

  const AuthErrorBanner({Key? key, this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String text = (message ?? '').trim();
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.12),
        border: Border.all(color: Colors.redAccent.withOpacity(0.6)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.start,
              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
