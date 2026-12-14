import 'package:emart_seller/l10n/tr.dart';
import 'dart:io';

import 'package:emart_seller/const/const.dart';
import 'package:emart_seller/services/product_helpers.dart';
import 'package:emart_seller/controllers/profile_controller.dart';
import 'package:emart_seller/widgets/loading_indecator.dart';

import '../../widgets/auth_error_banner.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/text_style.dart';

class EditProfileScreen extends StatefulWidget {
  final String? userName;
  const EditProfileScreen({Key? key, this.userName}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  var controller = Get.find<ProfileController>();
  @override
  void initState() {
    controller.nameController.text = widget.userName!;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: purpleColor,
        appBar: AppBar(
          title: boldText(
            text: editProfile,
            size: 16.0,
          ),
          actions: [
            controller.isLoading.value
                ? loadingIndicator(circleColor: white)
                : TextButton(
                    onPressed: () async {
                      controller.isLoading(true);

                      ///if image is not selected
                      if (controller.profileImPath.value.isNotEmpty) {
                        await controller.uploadProfileImage();
                        await controller.updateProfileImage(
                          imgUrl: controller.profileImageLink,
                        );

                        VxToast.show(context, msg: tr("Updated"));
                        controller.isLoading(false);
                      } else {
                        controller.profileImageLink =
                            controller.snapshotData['image_url'];
                        VxToast.show(context, msg: tr("Wrong one"));
                        controller.isLoading(false);
                      }

                      // A password change goes through Firebase Auth: the old
                      // password is checked there, not against a copy in the
                      // database. Both fields empty means the name or the photo
                      // is being saved on its own.
                      final bool wantsPassword =
                          controller.oldPassController.text.isNotEmpty ||
                              controller.newPassController.text.isNotEmpty;
                      controller.passwordError.value = null;
                      if (!wantsPassword) {
                        await controller.updateProfile(
                            imgUrl: controller.profileImageLink,
                            name: controller.nameController.text);
                      } else {
                        final String? error =
                            await controller.changeAuthPassword(
                                email: controller.snapshotData['email'],
                                password: controller.oldPassController.text,
                                newPassword: controller.newPassController.text);
                        if (error == null) {
                          await controller.updateProfile(
                              imgUrl: controller.profileImageLink,
                              name: controller.nameController.text);
                          controller.oldPassController.clear();
                          controller.newPassController.clear();
                          VxToast.show(context, msg: tr("Updated"));
                        } else {
                          // In words, under the fields. Never the raw error.
                          controller.passwordError.value = error;
                          controller.isLoading(false);
                        }
                      }
                    },
                    child: normalText(
                      text: save,
                    ),
                  ),
          ],
        ),
        // The form scrolls: the field being typed into moves above the
        // keyboard instead of disappearing behind it.
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
              left: 8,
              right: 8,
              top: 8,
              bottom: 8 + MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            children: [
              /// if data image url and controller path is empty

              controller.snapshotData['image_url'] == '' &&
                      controller.profileImPath.isEmpty
                  ? Image.asset(
                      productImg,
                      width: 100,
                      fit: BoxFit.cover,
                    ).box.roundedFull.clip(Clip.antiAlias).make()

                  ///if data is not empty but controller path in empty

                  : controller.snapshotData['image_url'] != '' &&
                          controller.profileImPath.isEmpty
                      ? avatarImage(controller.snapshotData['image_url'], width: 100).box.roundedFull.clip(Clip.antiAlias).make()

                      /// else if controller path is not empty but data image url is

                      : Image.file(
                          File(controller.profileImPath.value),
                          width: 100,
                          fit: BoxFit.cover,
                        ).box.roundedFull.clip(Clip.antiAlias).make(),

              // Image.asset(
              //   productImg,
              //   width: 150,
              // ).box.roundedFull.clip(Clip.antiAlias).make(),
              10.heightBox,
              ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: white),
                  onPressed: () {
                    controller.changeImage(context);
                  },
                  child: normalText(text: changeImage, color: fontGrey)),
              10.heightBox,
              const Divider(
                color: Color(0xFFE7EAEC),
              ),
              Align(
                  alignment: Alignment.centerLeft,
                  child: boldText(text: tr("Change your Password"))),
              10.heightBox,
              customTextField(
                  label: name,
                  hint: tr("Type your name"),
                  controller: controller.nameController),
              10.heightBox,
              customTextField(
                  label: password,
                  hint: passwordHint,
                  controller: controller.oldPassController,
                  isPass: true),
              10.heightBox,
              customTextField(
                  label: confirmPassword,
                  hint: passwordHint,
                  controller: controller.newPassController,
                  isPass: true),
              AuthErrorBanner(message: controller.passwordError.value),
            ],
          ),
        ),
      ),
    );
  }
}
