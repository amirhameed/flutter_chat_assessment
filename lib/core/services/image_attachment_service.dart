import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../errors/failures.dart';
import '../utils/result.dart';

class ImageAttachmentService {
  ImageAttachmentService({ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<Result<String>> pickFromGallery() async {
    final granted = await _ensurePhotos();
    if (!granted) {
      return const Error(
        PermissionFailure('Photo library permission denied'),
      );
    }
    return _pick(ImageSource.gallery);
  }

  Future<Result<String>> pickFromCamera() async {
    final granted = await _ensureCamera();
    if (!granted) {
      return const Error(PermissionFailure('Camera permission denied'));
    }
    return _pick(ImageSource.camera);
  }

  Future<Result<String>> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file == null) {
        return const Error(ValidationFailure('No image selected'));
      }
      return Success(file.path);
    } catch (_) {
      return const Error(ChatFailure('Could not pick image'));
    }
  }

  Future<bool> _ensureCamera() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> _ensurePhotos() async {
    if (await Permission.photos.request().isGranted) return true;
    return Permission.storage.request().isGranted;
  }
}
