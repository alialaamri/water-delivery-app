// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:suqya/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:suqya/features/profile/domain/usecases/upload_profile_image_usecase.dart';
import 'package:suqya/features/profile/domain/usecases/update_profile_data_usecase.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final UploadProfileImageUseCase uploadProfileImageUseCase;
  final UpdateProfileDataUseCase updateProfileDataUseCase;
  final AuthCubit authCubit;

  ProfileCubit({
    required this.uploadProfileImageUseCase,
    required this.updateProfileDataUseCase,
    required this.authCubit,
  }) : super(ProfileInitial());

  Future<void> pickAndUploadImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: source);
      
      if (pickedFile != null) {
        // Crop the image
        CroppedFile? croppedFile = await ImageCropper().cropImage(
          sourcePath: pickedFile.path,
          aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'crop_image', // will be translated if needed, or simple string
              toolbarColor: Colors.teal,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: true,
            ),
            IOSUiSettings(
              title: 'crop_image',
              aspectRatioLockEnabled: true,
            ),
          ],
        );

        if (croppedFile != null) {
          emit(ProfileLoading());
          final file = File(croppedFile.path);
          final result = await uploadProfileImageUseCase(file);
          
          result.fold(
            (failure) => emit(ProfileError(message: failure.message)),
            (user) {
              authCubit.updateUser(user);
              emit(ProfileSuccess(user: user, message: 'profile_updated'));
            },
          );
        }
      }
    } catch (e) {
      emit(const ProfileError(message: 'error_occurred'));
    }
  }

  Future<void> updateProfileData(String newName, String newPhone) async {
    emit(ProfileLoading());
    final result = await updateProfileDataUseCase(newName, newPhone);
    
    result.fold(
      (failure) => emit(ProfileError(message: failure.message)),
      (user) {
        authCubit.updateUser(user);
        emit(ProfileSuccess(user: user, message: 'profile_updated'));
      },
    );
  }
}
