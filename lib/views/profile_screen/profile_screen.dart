import 'package:emart_seller/l10n/tr.dart';
import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/appearance.dart';
import 'package:emart_seller/services/language.dart';
import 'package:emart_seller/services/push.dart';
import 'package:emart_seller/controllers/auth_controller.dart';
import 'package:emart_seller/controllers/profile_controller.dart';
import 'package:emart_seller/services/data_errors.dart';
import 'package:emart_seller/services/store_api.dart';
import 'package:emart_seller/widgets/ordbek_widgets.dart';
import 'package:emart_seller/widgets/settings_tile.dart';
import 'package:emart_seller/views/auth_screen/login_screen.dart';
import 'package:emart_seller/views/messages_screen/messages_screen.dart';
import 'package:emart_seller/views/profile_screen/edit_prfile_screen.dart';
import 'package:emart_seller/views/shop_screen/shop_settings_screen.dart';
import 'package:emart_seller/views/shop_screen/delivery_prices_screen.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';
import 'package:emart_seller/services/doc.dart';
import 'package:emart_seller/widgets/text_style.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var controller = Get.put(ProfileController());
    return Scaffold(
        backgroundColor: surfaceColor,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: boldText(text: settings, size: 16.0, color: inkColor),
          actions: [
            IconButton(
                onPressed: () => chooseLanguage(context),
                icon: const Icon(Icons.language)),
            IconButton(
                onPressed: () {
                  Get.to(EditProfileScreen(
                    userName: docText(controller.snapshotData, 'vendor_name'),
                  ));
                },
                icon: const Icon(Icons.edit)),
            TextButton(
                onPressed: () async {
                  await Get.find<AuthController>()
                      .signupMethod(context: context);
                  VxToast.show(context, msg: "Logged out");
                  Get.offAll(() => const LoginScreen());
                },
                child: normalText(text: logout))
          ],
        ),
        body: signedInUser == null
            ? EmptyState(
                icon: Icons.lock_outline_rounded,
                title: tr('Sign in to see your shop'),
                subtitle: tr('Your shop details appear here once you are in.'),
              )
            : FutureBuilder(
          future: StoreApi.profile(signedInUser!.uid),
          builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot) {
            if (snapshot.hasError) {
              return EmptyState(
                icon: Icons.cloud_off_rounded,
                title: friendlyDataError(snapshot.error!),
                subtitle: tr('Pull down to try again'),
              );
            }
            if (!snapshot.hasData) {
              return loadingIndicator();
            } else {
              controller.snapshotData =
                  docData(snapshot.data) ?? <String, dynamic>{};
              return Column(
                children: [
                  ListTile(
                    leading: docText(controller.snapshotData, 'image_url').isEmpty
                        ? Image.asset(
                            productImg,
                            width: 100,
                            fit: BoxFit.cover,
                          ).box.roundedFull.clip(Clip.antiAlias).make()
                        : Image.network(
                            docText(controller.snapshotData, 'image_url'),
                            width: 100,
                            height: 100,
                          ).box.roundedFull.clip(Clip.antiAlias).make(),
                    // leading: Image.asset(productImg)
                    //     .box
                    //     .roundedFull
                    //     .clip(Clip.antiAlias)
                    //     .make(),
                    title: boldText(
                        text: docText(controller.snapshotData, 'vendor_name',
                            fallback: appName)),
                    subtitle: normalText(
                        text: docText(controller.snapshotData, 'email')),
                  ),
                  const Divider(),
                  10.heightBox,
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Column(
                      children: List.generate(
                        profileButtonIcons.length,
                        (index) => SettingsTile(
                          icon: profileButtonIcons[index],
                          title: tr(profileButtonTitles[index]),
                          onTap: () {
                            switch (index) {
                              case 0:
                                Get.to(() => ShopSettings());
                                break;
                              case 1:
                                Get.to(() => DeliveryPrices());
                                break;
                              case 2:
                                Get.to(() => MessagesScreen());
                                break;
                              case 3:
                                chooseLanguage(context);
                                break;
                              case 4:
                                chooseAppearance(context);
                                break;
                              case 5:
                                Push.askFromSettings(context);
                                break;
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
          },
        ));
  }
}
