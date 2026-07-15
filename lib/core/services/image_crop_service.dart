import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:home_management_app/core/services/qwen_vision_service.dart';
import 'package:home_management_app/core/theme/colors.dart';
import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ImageCropService {
  static Future<String?> cropAndPersist({
    required String sourceImagePath,
    required NormalizedCropBox cropBox,
    ScanMode mode = ScanMode.object,
    Iterable<NormalizedCropBox> siblingCropBoxes = const [],
    double? paddingFactor,
    int minSide = 20,
  }) async {
    final effectivePadding = paddingFactor ?? _defaultPaddingFactorFor(mode);
    final sourceFile = File(sourceImagePath);
    if (!await sourceFile.exists()) return null;

    final bytes = await sourceFile.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) return null;

    final validation = validateCropBox(
      cropBox: cropBox,
      mode: mode,
      siblingCropBoxes: siblingCropBoxes,
      imageWidth: image.width,
      imageHeight: image.height,
      minSide: minSide,
    );
    if (!validation.isAllowed) {
      return null;
    }

    final _PixelRect? finalRect;
    if (mode == ScanMode.order) {
      finalRect = _toOrderSquareRect(
        cropBox: cropBox,
        imageWidth: image.width,
        imageHeight: image.height,
        minSide: minSide,
      );
    } else {
      finalRect = _toPixelRect(
        cropBox: cropBox,
        imageWidth: image.width,
        imageHeight: image.height,
        paddingFactor: effectivePadding,
        minSide: minSide,
      );
    }
    if (finalRect == null) return null;

    final cropped = img.copyCrop(
      image,
      x: finalRect.x,
      y: finalRect.y,
      width: finalRect.width,
      height: finalRect.height,
    );

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/item_images/crops');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final destPath = '${imagesDir.path}/${const Uuid().v4()}.jpg';
    final destFile = File(destPath);
    await destFile.writeAsBytes(img.encodeJpg(cropped, quality: 90));
    return destPath;
  }

  static CropBoxValidationResult validateCropBox({
    required NormalizedCropBox cropBox,
    required ScanMode mode,
    required Iterable<NormalizedCropBox> siblingCropBoxes,
    int? imageWidth,
    int? imageHeight,
    int minSide = 20,
  }) {
    if (cropBox.width <= 0 || cropBox.height <= 0) {
      return const CropBoxValidationResult(false, 'empty_size');
    }
    if (cropBox.x < 0 || cropBox.y < 0) {
      return const CropBoxValidationResult(false, 'negative_origin');
    }
    if (cropBox.x + cropBox.width > 1 || cropBox.y + cropBox.height > 1) {
      return const CropBoxValidationResult(false, 'out_of_bounds');
    }

    final area = cropBox.width * cropBox.height;
    final aspectRatio = cropBox.width / cropBox.height;
    if (aspectRatio < 0.2 || aspectRatio > 5) {
      return const CropBoxValidationResult(false, 'extreme_aspect_ratio');
    }

    if (imageWidth != null && imageHeight != null && mode != ScanMode.order) {
      final width = cropBox.width * imageWidth;
      final height = cropBox.height * imageHeight;
      if (width < minSide || height < minSide) {
        return const CropBoxValidationResult(false, 'below_min_side');
      }
    }

    if (mode == ScanMode.order) {
      if (area < 0.0001) {
        return const CropBoxValidationResult(false, 'too_small_for_order');
      }
      if (area > 0.35) {
        return const CropBoxValidationResult(false, 'too_large_for_order');
      }
      for (final sibling in siblingCropBoxes) {
        if (identical(sibling, cropBox)) continue;
        if (_intersectionOverUnion(cropBox, sibling) >= 0.85) {
          return const CropBoxValidationResult(false, 'duplicate_order_box');
        }
      }
    }

    return const CropBoxValidationResult(true, null);
  }

  static double _intersectionOverUnion(
    NormalizedCropBox a,
    NormalizedCropBox b,
  ) {
    final left = math.max(a.x, b.x);
    final top = math.max(a.y, b.y);
    final right = math.min(a.x + a.width, b.x + b.width);
    final bottom = math.min(a.y + a.height, b.y + b.height);
    final intersectionWidth = math.max(0.0, right - left);
    final intersectionHeight = math.max(0.0, bottom - top);
    final intersectionArea = intersectionWidth * intersectionHeight;
    if (intersectionArea <= 0) return 0;

    final unionArea = (a.width * a.height) + (b.width * b.height) - intersectionArea;
    if (unionArea <= 0) return 0;
    return intersectionArea / unionArea;
  }

  static double _defaultPaddingFactorFor(ScanMode mode) {
    switch (mode) {
      case ScanMode.object:
        return 0.18;
      case ScanMode.order:
        return 0.08;
      case ScanMode.receipt:
      case ScanMode.label:
        return 0.05;
    }
  }

  static _PixelRect? _toOrderSquareRect({
    required NormalizedCropBox cropBox,
    required int imageWidth,
    required int imageHeight,
    required int minSide,
    double minRatio = 0.10,
    double maxRatio = 0.22,
  }) {
    if (imageWidth <= 0 || imageHeight <= 0) return null;

    final centerX = ((cropBox.x + cropBox.width / 2) * imageWidth).round();
    final centerY = ((cropBox.y + cropBox.height / 2) * imageHeight).round();

    final shorterEdgePx = math.min(cropBox.width, cropBox.height) * imageWidth;
    final minPx = math.max(minSide.toDouble(), minRatio * imageWidth);
    final maxPx = math.min(
      maxRatio * imageWidth,
      math.min(imageWidth, imageHeight).toDouble(),
    );
    if (minPx > maxPx) return null;

    final side = shorterEdgePx.clamp(minPx, maxPx).round();
    if (side < minSide) return null;

    var left = centerX - side ~/ 2;
    var top = centerY - side ~/ 2;
    if (left < 0) left = 0;
    if (top < 0) top = 0;
    if (left + side > imageWidth) left = imageWidth - side;
    if (top + side > imageHeight) top = imageHeight - side;
    if (left < 0 || top < 0) return null;

    return _PixelRect(x: left, y: top, width: side, height: side);
  }

  static _PixelRect? _toPixelRect({
    required NormalizedCropBox cropBox,
    required int imageWidth,
    required int imageHeight,
    required double paddingFactor,
    required int minSide,
  }) {
    if (imageWidth <= 0 || imageHeight <= 0) return null;

    final left = cropBox.x * imageWidth;
    final top = cropBox.y * imageHeight;
    final width = cropBox.width * imageWidth;
    final height = cropBox.height * imageHeight;
    if (width < minSide || height < minSide) return null;

    final paddingX = width * paddingFactor;
    final paddingY = height * paddingFactor;

    final clampedLeft = math.max(0, (left - paddingX).floor());
    final clampedTop = math.max(0, (top - paddingY).floor());
    final clampedRight = math.min(imageWidth, (left + width + paddingX).ceil());
    final clampedBottom = math.min(imageHeight, (top + height + paddingY).ceil());

    final rectWidth = clampedRight - clampedLeft;
    final rectHeight = clampedBottom - clampedTop;
    if (rectWidth < minSide || rectHeight < minSide) return null;

    return _PixelRect(
      x: clampedLeft,
      y: clampedTop,
      width: rectWidth,
      height: rectHeight,
    );
  }

  /// Opens the native image cropper UI and persists the cropped result to
  /// the app's crop directory. Returns the saved file path, or null if the
  /// user cancels or persistence fails.
  static Future<String?> cropWithUI({
    required String sourceImagePath,
    required String toolbarTitle,
  }) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: sourceImagePath,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 90,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: toolbarTitle,
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
          hideBottomControls: false,
          lockAspectRatio: false,
          initAspectRatio: CropAspectRatioPreset.original,
        ),
        IOSUiSettings(
          title: toolbarTitle,
          rotateButtonsHidden: false,
          aspectRatioLockEnabled: false,
          resetAspectRatioEnabled: true,
        ),
      ],
    );
    if (cropped == null) return null;

    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/item_images/crops');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    final destPath = '${imagesDir.path}/${const Uuid().v4()}.jpg';
    try {
      await File(cropped.path).copy(destPath);
      return destPath;
    } catch (_) {
      return null;
    }
  }
}

class CropBoxValidationResult {
  final bool isAllowed;
  final String? reason;

  const CropBoxValidationResult(this.isAllowed, this.reason);
}

class _PixelRect {
  final int x;
  final int y;
  final int width;
  final int height;

  const _PixelRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });
}
