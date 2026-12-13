import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/widgets/text_style.dart';

/// How far a field scrolls itself clear of the keyboard when it takes focus.
///
/// Every form uses this, so a field near the bottom of a long form is never
/// left behind the keyboard.
EdgeInsets keyboardScrollPadding(BuildContext context) =>
    EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20);

Widget customTextField(
    {label, hint, controller, isDesc = false, isPass = false, color = white}) {
  return _FieldBody(
    label: label,
    hint: hint,
    controller: controller,
    isDesc: isDesc == true,
    isPass: isPass == true,
    color: color,
  );
}

/// A password field gets an eye control inside it: tapping shows the text,
/// tapping again hides it. It is the field's suffix, so it sits on the trailing
/// side in both Arabic and English, with a full 48x48 touch target.
class _FieldBody extends StatefulWidget {
  final dynamic label;
  final dynamic hint;
  final dynamic controller;
  final bool isDesc;
  final bool isPass;
  final Color color;

  const _FieldBody(
      {Key? key,
      this.label,
      this.hint,
      this.controller,
      this.isDesc = false,
      this.isPass = false,
      this.color = white})
      : super(key: key);

  @override
  State<_FieldBody> createState() => _FieldBodyState();
}

class _FieldBodyState extends State<_FieldBody> {
  late bool _hidden = widget.isPass;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      scrollPadding: keyboardScrollPadding(context),
      obscureText: widget.isPass && _hidden,
      style: const TextStyle(color: inkColor),
      maxLines: widget.isDesc ? 4 : 1,
      decoration: InputDecoration(
          isDense: true,
          label: normalText(text: widget.label),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: widget.color),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: widget.color),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: widget.color),
          ),
          hintText: widget.hint,
          hintStyle: const TextStyle(color: darkFontGrey),
          suffixIcon: widget.isPass
              ? IconButton(
                  key: const Key('password-visibility-toggle'),
                  tooltip: _hidden ? tr('Show password') : tr('Hide password'),
                  constraints:
                      const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(
                    _hidden ? Icons.visibility_off : Icons.visibility,
                    color: fontGrey,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                )
              : null),
    );
  }
}
