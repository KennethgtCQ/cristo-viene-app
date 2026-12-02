import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class FotoPerfilService {
  static Future<String?> elegir(ImageSource origen) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final archivo = await ImagePicker().pickImage(
      source: origen,
      maxWidth: 1000,
      maxHeight: 1000,
    );
    if (archivo == null) return null;
    final original = await archivo.readAsBytes();
    for (final calidad in [85, 65, 45]) {
      final jpeg = await FlutterImageCompress.compressWithList(
        original,
        minHeight: 500,
        minWidth: 500,
        quality: calidad,
        format: CompressFormat.jpeg,
      );
      if (jpeg.length > 200 * 1024) continue;
      final ref = FirebaseStorage.instance.ref(
        'usuarios/$uid/perfil/avatar.jpg',
      );
      await ref.putData(
        jpeg,
        SettableMetadata(contentType: 'image/jpeg', cacheControl: 'no-cache'),
      );
      final url = await ref.getDownloadURL();
      final foto = Uri.parse(url);
      final nuevaUrl = foto
          .replace(
            queryParameters: {
              ...foto.queryParameters,
              'v': DateTime.now().millisecondsSinceEpoch.toString(),
            },
          )
          .toString();
      await FirebaseFirestore.instance.collection('usuarios').doc(uid).update({
        'fotoUrl': nuevaUrl,
        'fechaActualizacion': FieldValue.serverTimestamp(),
      });
      return nuevaUrl;
    }
    throw StateError('Imagen demasiado grande.');
  }
}
