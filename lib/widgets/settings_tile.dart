import 'package:emart_seller/const/const.dart';

/// One row of the settings list.
///
/// The icons used to be drawn white, which on this screen's light background
/// made them invisible: the shop settings gear and the messages bubble were
/// both blank. They take the ink colour now, so they read as buttons.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    Key? key,
    required this.icon,
    required this.title,
    this.onTap,
  }) : super(key: key);

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: inkColor),
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, color: inkColor),
      ),
      trailing: const Icon(Icons.chevron_right, color: fontGrey, size: 20),
    );
  }
}
