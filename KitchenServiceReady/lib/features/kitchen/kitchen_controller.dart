import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kitchen_service_ready/core/api_client.dart';
import 'package:kitchen_service_ready/core/prefs.dart';
import 'package:kitchen_service_ready/features/kitchen/kitchen_models.dart';
import 'package:kitchen_service_ready/features/kitchen/kitchen_repository.dart';
import 'package:kitchen_service_ready/features/kitchen/new_order_sound.dart';

class KitchenController extends ChangeNotifier {
  KitchenController({
    required this.prefs,
    required this.repository,
    required this.sound,
  });

  final AppPrefs prefs;
  final KitchenRepository repository;
  final NewOrderSound sound;

  List<KitchenOrder> orders = [];
  bool loading = false;
  String? error;
  Timer? _timer;
  Set<String> _knownHeaderIds = {};
  Set<String> _knownLineIds = {};
  bool _seeded = false;

  Future<void> start() async {
    await sound.prepare();
    await refresh(playSound: false);
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: prefs.pollSeconds), (_) {
      refresh(playSound: true);
    });
  }

  void applyPollInterval() => _restartTimer();

  Future<void> refresh({bool playSound = true}) async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final next = await repository.fetchLive();
      _detectNewAndMaybeBeep(next, playSound: playSound);
      orders = next;
    } on ApiException catch (e) {
      error = e.message;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _detectNewAndMaybeBeep(List<KitchenOrder> next, {required bool playSound}) {
    final headers = <String>{};
    final lines = <String>{};
    for (final o in next) {
      if (o.headerId.isNotEmpty) headers.add(o.headerId);
      for (final l in o.lines) {
        if (l.id.isNotEmpty) lines.add(l.id);
      }
    }

    if (!_seeded) {
      _knownHeaderIds = headers;
      _knownLineIds = lines;
      _seeded = true;
      return;
    }

    final newHeaders = headers.difference(_knownHeaderIds);
    final newLines = lines.difference(_knownLineIds);
    _knownHeaderIds = headers;
    _knownLineIds = lines;

    if (playSound && (newHeaders.isNotEmpty || newLines.isNotEmpty)) {
      sound.play();
    }
  }

  Future<void> setStatusForLines(List<String> lineIds, int status) async {
    if (lineIds.isEmpty) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final next = await repository.updateStatuses(lineIds, status);
      _detectNewAndMaybeBeep(next, playSound: false);
      orders = next;
    } on ApiException catch (e) {
      error = e.message;
      await refresh(playSound: false);
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    sound.dispose();
    super.dispose();
  }
}
