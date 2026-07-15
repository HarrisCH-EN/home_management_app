import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_management_app/core/services/qwen_vision_service.dart';
import 'package:home_management_app/core/services/image_crop_service.dart';
import 'package:image_picker/image_picker.dart';

abstract interface class AddItemVisionService {
  Future<List<RecognizedItem>> recognizeMultiple(
    String imagePath, {
    ScanMode mode = ScanMode.object,
  });

  Future<LabelInfo> recognizeLabel(String imagePath);
}

class DefaultAddItemVisionService implements AddItemVisionService {
  const DefaultAddItemVisionService();

  @override
  Future<List<RecognizedItem>> recognizeMultiple(
    String imagePath, {
    ScanMode mode = ScanMode.object,
  }) {
    return QwenVisionService.recognizeMultiple(imagePath, mode: mode);
  }

  @override
  Future<LabelInfo> recognizeLabel(String imagePath) {
    return QwenVisionService.recognizeLabel(imagePath);
  }
}

abstract interface class AddItemImagePickerService {
  Future<XFile?> pickImage({required ImageSource source, double? maxWidth});
}

class DefaultAddItemImagePickerService implements AddItemImagePickerService {
  DefaultAddItemImagePickerService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<XFile?> pickImage({required ImageSource source, double? maxWidth}) {
    return _picker.pickImage(source: source, maxWidth: maxWidth);
  }
}

abstract interface class AddItemCropService {
  Future<String?> cropAndPersist({
    required String sourceImagePath,
    required NormalizedCropBox cropBox,
    ScanMode mode = ScanMode.object,
    Iterable<NormalizedCropBox> siblingCropBoxes = const [],
    double? paddingFactor,
    int minSide = 20,
  });

  Future<String?> cropWithUI({
    required String sourceImagePath,
    required String toolbarTitle,
  });
}

class DefaultAddItemCropService implements AddItemCropService {
  const DefaultAddItemCropService();

  @override
  Future<String?> cropAndPersist({
    required String sourceImagePath,
    required NormalizedCropBox cropBox,
    ScanMode mode = ScanMode.object,
    Iterable<NormalizedCropBox> siblingCropBoxes = const [],
    double? paddingFactor,
    int minSide = 20,
  }) {
    return ImageCropService.cropAndPersist(
      sourceImagePath: sourceImagePath,
      cropBox: cropBox,
      mode: mode,
      siblingCropBoxes: siblingCropBoxes,
      paddingFactor: paddingFactor,
      minSide: minSide,
    );
  }

  @override
  Future<String?> cropWithUI({
    required String sourceImagePath,
    required String toolbarTitle,
  }) {
    return ImageCropService.cropWithUI(
      sourceImagePath: sourceImagePath,
      toolbarTitle: toolbarTitle,
    );
  }
}

final addItemVisionServiceProvider = Provider<AddItemVisionService>((ref) {
  return const DefaultAddItemVisionService();
});

final addItemImagePickerServiceProvider = Provider<AddItemImagePickerService>((
  ref,
) {
  return DefaultAddItemImagePickerService();
});

final addItemCropServiceProvider = Provider<AddItemCropService>((ref) {
  return const DefaultAddItemCropService();
});
