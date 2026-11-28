import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

import '../../core/tenant/restaurant.dart';
import '../models/menu.dart';
import '../repos/misc_repos.dart';

/// Creates sample restaurants (with logo, banner, categories and products) so a
/// new platform can be shown to clients or tested straight away.
/// Only the platform owner can run it (Firestore rules enforce that).
class DemoSeeder {
  DemoSeeder._();

  static const ownerPassword = 'Demo@1234';

  /// Returns a human-readable line for each restaurant it handled.
  static Future<List<String>> run() async {
    final list = jsonDecode(await rootBundle.loadString('assets/demo/demo.json')) as List;
    final repo = RestaurantRepo();
    final db = FirebaseFirestore.instance;
    final log = <String>[];

    for (final raw in list) {
      final r = raw as Map<String, dynamic>;
      final code = r['code'] as String;
      if (await repo.codeTaken(code)) {
        log.add('${r['name']}: already exists, skipped');
        continue;
      }

      // Owner login on a throw-away app so the platform owner stays signed in.
      final temp = await Firebase.initializeApp(
        name: 'demo-${DateTime.now().microsecondsSinceEpoch}',
        options: Firebase.app().options,
      );
      try {
        final auth = FirebaseAuth.instanceFor(app: temp);
        String uid;
        try {
          uid = (await auth.createUserWithEmailAndPassword(
                  email: r['owner'] as String, password: ownerPassword))
              .user!
              .uid;
        } on FirebaseAuthException catch (e) {
          if (e.code != 'email-already-in-use') rethrow;
          uid = (await auth.signInWithEmailAndPassword(
                  email: r['owner'] as String, password: ownerPassword))
              .user!
              .uid;
        }
        await auth.signOut();

        final id = await repo.create(
          Restaurant(
            id: '',
            name: r['name'] as String,
            code: code,
            tagline: r['tagline'] as String,
            logoUrl: r['logoUrl'] as String,
            bannerUrl: r['bannerUrl'] as String,
            primaryColor: r['primary'] as int,
            secondaryColor: r['secondary'] as int,
            phone: r['phone'] as String,
            address: r['address'] as String,
            deliveryFee: (r['delivery'] as num).toDouble(),
            freeDeliveryAbove: (r['free_above'] as num).toDouble(),
            discountPercent: (r['discount'] as num).toDouble(),
          ),
          uid,
        );
        await repo.assignOwner(uid, id, '${r['name']} Owner', r['owner'] as String);

        final base = db.collection('restaurants').doc(id);
        var batch = db.batch();
        var n = 0;
        Future<void> flush() async {
          await batch.commit();
          batch = db.batch();
          n = 0;
        }

        var sort = 0;
        for (final c in r['cats'] as List) {
          final cat = base.collection('categories').doc();
          batch.set(
              cat, MenuCategory(id: '', name: c['name'] as String, imageUrl: c['imageUrl'] as String, sort: sort++).toMap());
          n++;
          for (final i in c['items'] as List) {
            batch.set(
              base.collection('items').doc(),
              MenuItem(
                id: '',
                categoryId: cat.id,
                name: i['name'] as String,
                description: i['description'] as String,
                price: (i['price'] as num).toDouble(),
                oldPrice: (i['oldPrice'] as num).toDouble(),
                imageUrl: i['imageUrl'] as String,
                prepTime: i['prepTime'] as String,
                isFeatured: i['featured'] as bool,
              ).toMap(),
            );
            if (++n >= 400) await flush();
          }
        }
        if (n > 0) await flush();
        log.add('${r['name']}: created (code $code, owner ${r['owner']})');
      } finally {
        await temp.delete();
      }
    }
    return log;
  }
}
