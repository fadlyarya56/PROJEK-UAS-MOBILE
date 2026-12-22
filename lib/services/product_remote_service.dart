import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:projek_uas_mobile/models/product.dart';

/// Kontrak layanan data jarak jauh untuk sinkronisasi CRUD produk.
abstract class ProductRemoteService {
  bool get isAvailable;

  Future<List<Product>> fetchProducts();
  Future<String> createProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String remoteId);
}

/// Implementasi [ProductRemoteService] menggunakan Cloud Firestore.
///
/// Secara otomatis nonaktif jika Firebase belum diinisialisasi agar fitur
/// offline SQLite tetap berjalan tanpa crash.
class FirestoreProductService implements ProductRemoteService {
  FirestoreProductService([this._firestore]);

  final FirebaseFirestore? _firestore;

  @override
  bool get isAvailable => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _collection =>
      (_firestore ?? FirebaseFirestore.instance).collection('products');

  @override
  Future<List<Product>> fetchProducts() async {
    if (!isAvailable) return const [];
    final snapshot =
        await _collection.where('is_active', isEqualTo: true).get();
    return snapshot.docs
        .map((doc) => Product.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<String> createProduct(Product product) async {
    final docRef = await _collection.add({
      ...product.toFirestore(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return docRef.id;
  }

  @override
  Future<void> updateProduct(Product product) async {
    if (product.remoteId == null) return;
    await _collection.doc(product.remoteId).set({
      ...product.toFirestore(),
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> deleteProduct(String remoteId) async {
    await _collection.doc(remoteId).set({
      'is_active': false,
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
