import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../config/constants.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();

  Future<bool> setDocument(
    String collection,
    String documentId,
    Map<String, dynamic> data, {
    bool merge = false,
  }) async {
    try {
      await _firestore.collection(collection).doc(documentId).set(
            data,
            SetOptions(merge: merge),
          );
      _logger.i('Document set: $collection/$documentId');
      return true;
    } catch (e) {
      _logger.e('Error setting document: $e');
      return false;
    }
  }

  Future<bool> updateDocument(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection(collection).doc(documentId).update(data);
      _logger.i('Document updated: $collection/$documentId');
      return true;
    } catch (e) {
      _logger.e('Error updating document: $e');
      return false;
    }
  }

  Future<bool> deleteDocument(String collection, String documentId) async {
    try {
      await _firestore.collection(collection).doc(documentId).delete();
      _logger.i('Document deleted: $collection/$documentId');
      return true;
    } catch (e) {
      _logger.e('Error deleting document: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> getDocument(
    String collection,
    String documentId,
  ) async {
    try {
      final doc = await _firestore.collection(collection).doc(documentId).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      _logger.e('Error getting document: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getDocuments(
    String collection, {
    String? orderBy,
    bool descending = false,
    int? limit,
    String? whereField,
    dynamic whereValue,
  }) async {
    try {
      Query query = _firestore.collection(collection);

      if (whereField != null && orderBy == null) {
        query = query.where(whereField, isEqualTo: whereValue);
      }

      if (orderBy != null && whereField == null) {
        query = query.orderBy(orderBy, descending: descending);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      var results = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['_documentId'] = doc.id;
        return data;
      }).toList();
      
      if (whereField != null && orderBy != null) {
        results = results.where((doc) => doc[whereField] == whereValue).toList();
        if (orderBy != null) {
          results.sort((a, b) {
            final aVal = a[orderBy];
            final bVal = b[orderBy];
            if (descending) {
              return bVal.compareTo(aVal);
            } else {
              return aVal.compareTo(bVal);
            }
          });
        }
      }
      
      return results;
    } catch (e) {
      _logger.e('Error getting documents from $collection: $e');
      return [];
    }
  }

  Stream<QuerySnapshot> getDocumentsStream(
    String collection, {
    String? orderBy,
    bool descending = false,
    int? limit,
    String? whereField,
    dynamic whereValue,
  }) {
    Query query = _firestore.collection(collection);

    if (whereField != null) {
      query = query.where(whereField, isEqualTo: whereValue);
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots();
  }

  Future<bool> incrementField(
    String collection,
    String documentId,
    String field,
    int value,
  ) async {
    try {
      await _firestore.collection(collection).doc(documentId).update({
        field: FieldValue.increment(value),
      });
      _logger.i('Field incremented: $collection/$documentId/$field');
      return true;
    } catch (e) {
      _logger.e('Error incrementing field: $e');
      return false;
    }
  }

  Future<bool> addToArray(
    String collection,
    String documentId,
    String field,
    dynamic value,
  ) async {
    try {
      await _firestore.collection(collection).doc(documentId).update({
        field: FieldValue.arrayUnion([value]),
      });
      _logger.i('Value added to array: $collection/$documentId/$field');
      return true;
    } catch (e) {
      _logger.e('Error adding to array: $e');
      return false;
    }
  }

  Future<bool> removeFromArray(
    String collection,
    String documentId,
    String field,
    dynamic value,
  ) async {
    try {
      await _firestore.collection(collection).doc(documentId).update({
        field: FieldValue.arrayRemove([value]),
      });
      _logger.i('Value removed from array: $collection/$documentId/$field');
      return true;
    } catch (e) {
      _logger.e('Error removing from array: $e');
      return false;
    }
  }

  Future<String> createDocument(
    String collection,
    Map<String, dynamic> data,
  ) async {
    try {
      final docRef = await _firestore.collection(collection).add(data);
      _logger.i('Document created: $collection/${docRef.id}');
      return docRef.id;
    } catch (e) {
      _logger.e('Error creating document: $e');
      return '';
    }
  }

  Future<List<Map<String, dynamic>>> queryDocuments(
    String collection,
    String field,
    dynamic value,
  ) async {
    try {
      final snapshot = await _firestore
          .collection(collection)
          .where(field, isEqualTo: value)
          .get();
      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      _logger.e('Error querying documents: $e');
      return [];
    }
  }
}
