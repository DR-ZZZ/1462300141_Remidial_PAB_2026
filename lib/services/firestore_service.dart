import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import '../models/article_model.dart';

class FirestoreService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  bool _isOffline() {
    try {
      return firestore.app.options.projectId == "dummy-project-id";
    } catch (_) {
      return true;
    }
  }

  Future<void> saveUser({
    required String uid,
    required String name,
    required String email,
  }) async {
    if (_isOffline()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      Map<String, dynamic> userData = {
        "name": name,
        "email": email,
        "instagram": "",
        "profileImage": "",
      };
      await prefs.setString("mock_profile_$uid", jsonEncode(userData));
      _userStreamControllers[uid]?.add(userData);
      return;
    }

    await firestore.collection("users").doc(uid).set({
      "name": name,
      "email": email,
      "instagram": "",
      "profileImage": "",
    });
  }

  static final Map<String, StreamController<Map<String, dynamic>>> _userStreamControllers = {};
  static final Map<String, StreamController<List<Map<String, dynamic>>>> _favStreamControllers = {};

  Stream<Map<String, dynamic>?> getUserStream(String uid) {
    if (_isOffline()) {
      final controller = _userStreamControllers.putIfAbsent(
        uid,
        () => StreamController<Map<String, dynamic>>.broadcast(),
      );

      SharedPreferences.getInstance().then((prefs) {
        String? data = prefs.getString("mock_profile_$uid");
        if (data != null) {
          controller.add(jsonDecode(data));
        } else {
          controller.add({
            "name": "Offline User",
            "email": "offline@example.com",
            "instagram": "",
            "profileImage": "",
          });
        }
      });

      return controller.stream;
    }

    return firestore.collection("users").doc(uid).snapshots().map((doc) => doc.data());
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    if (_isOffline()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? existing = prefs.getString("mock_profile_$uid");
      Map<String, dynamic> profile = {};
      if (existing != null) {
        profile = jsonDecode(existing);
      }
      profile.addAll(data);
      await prefs.setString("mock_profile_$uid", jsonEncode(profile));
      _userStreamControllers[uid]?.add(profile);
      return;
    }

    await firestore.collection("users").doc(uid).update(data);
  }

  Future<bool> checkFavorite(String uid, int articleId) async {
    if (_isOffline()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      List<String> favs = prefs.getStringList("mock_favs_list_$uid") ?? [];
      return favs.contains(articleId.toString());
    }

    final doc = await firestore
        .collection("favorites")
        .doc("${uid}_$articleId")
        .get();
    return doc.exists;
  }

  Future<void> toggleFavorite(String uid, Article article, bool isFav) async {
    if (_isOffline()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      List<String> favsList = prefs.getStringList("mock_favs_list_$uid") ?? [];

      if (isFav) {
        if (!favsList.contains(article.id.toString())) {
          favsList.add(article.id.toString());
        }
        Map<String, dynamic> favItem = {
          "articleId": article.id,
          "title": article.title,
          "image": article.imageUrl,
          "newsSite": article.newsSite,
          "summary": article.summary,
          "userId": uid,
        };
        await prefs.setString("mock_fav_${uid}_${article.id}", jsonEncode(favItem));
      } else {
        favsList.remove(article.id.toString());
        await prefs.remove("mock_fav_${uid}_${article.id}");
      }

      await prefs.setStringList("mock_favs_list_$uid", favsList);
      await _triggerFavStreamUpdate(uid);
      return;
    }

    final docRef = firestore.collection("favorites").doc("${uid}_${article.id}");
    if (isFav) {
      await docRef.set({
        "userId": uid,
        "articleId": article.id,
        "title": article.title,
        "image": article.imageUrl,
        "newsSite": article.newsSite,
        "summary": article.summary,
        "timestamp": FieldValue.serverTimestamp(),
      });
    } else {
      await docRef.delete();
    }
  }

  Future<void> _triggerFavStreamUpdate(String uid) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> favsList = prefs.getStringList("mock_favs_list_$uid") ?? [];
    List<Map<String, dynamic>> items = [];
    for (String id in favsList) {
      String? data = prefs.getString("mock_fav_${uid}_$id");
      if (data != null) {
        items.add(jsonDecode(data));
      }
    }
    _favStreamControllers[uid]?.add(items);
  }

  Stream<List<Map<String, dynamic>>> getFavoritesStream(String uid) {
    if (_isOffline()) {
      final controller = _favStreamControllers.putIfAbsent(
        uid,
        () => StreamController<List<Map<String, dynamic>>>.broadcast(),
      );

      _triggerFavStreamUpdate(uid);

      return controller.stream;
    }

    return firestore
        .collection("favorites")
        .where("userId", isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.data()).toList();
    });
  }
}
