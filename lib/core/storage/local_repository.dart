import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../features/brand_settings/domain/brand_settings.dart';
import '../../features/tickets/domain/ticket.dart';

class LocalRepository {
  LocalRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _ticketsKey = 'mudi_tickets_v1';
  static const _brandKey = 'mudi_brand_settings_v1';
  static const _folioCounterKey = 'mudi_folio_counter_v1';
  static const _lastSupabaseRequestKey = 'mudi_last_supabase_request_v1';
  static const _uuid = Uuid();

  static Future<LocalRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalRepository(prefs);
  }

  // --- Brand Settings ---
  BrandSettings loadBrandSettings() {
    final raw = _prefs.getString(_brandKey);
    if (raw == null || raw.isEmpty) {
      return BrandSettings.defaults();
    }
    return BrandSettings.fromJson(raw);
  }

  Future<void> saveBrandSettings(BrandSettings settings) async {
    await _prefs.setString(_brandKey, settings.toJson());
  }

  // --- Tickets ---
  List<Ticket> loadTickets() {
    final raw = _prefs.getString(_ticketsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final list = jsonDecode(raw) as List<dynamic>;
    final tickets = list
        .map((e) => Ticket.fromMap(e as Map<String, dynamic>))
        .toList();
    tickets.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return tickets;
  }

  Future<void> saveTickets(List<Ticket> tickets) async {
    final encoded = jsonEncode(tickets.map((e) => e.toMap()).toList());
    await _prefs.setString(_ticketsKey, encoded);
  }

  Future<void> upsertTicket(Ticket ticket) async {
    final tickets = loadTickets();
    final index = tickets.indexWhere((t) => t.id == ticket.id);
    if (index >= 0) {
      tickets[index] = ticket.copyWith(
        updatedAt: DateTime.now(),
        syncStatus: 'pending',
      );
    } else {
      tickets.insert(0, ticket);
    }
    await saveTickets(tickets);
  }

  Future<void> deleteTicket(String id) async {
    final tickets = loadTickets()..removeWhere((t) => t.id == id);
    await saveTickets(tickets);
  }

  Future<String> nextFolio() async {
    final year = DateTime.now().year;
    final current = _prefs.getInt(_folioCounterKey) ?? 0;
    final next = current + 1;
    await _prefs.setInt(_folioCounterKey, next);
    final padded = next.toString().padLeft(4, '0');
    return 'MUDI-$year-$padded';
  }

  String newId() => _uuid.v4();

  // --- Keep-Alive Supabase (regla de 6 días) ---
  DateTime? getLastSupabaseRequest() {
    final raw = _prefs.getString(_lastSupabaseRequestKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> recordSupabaseRequest() async {
    await _prefs.setString(
      _lastSupabaseRequestKey,
      DateTime.now().toIso8601String(),
    );
  }

  bool shouldRunKeepAlive({DateTime? now}) {
    final last = getLastSupabaseRequest();
    if (last == null) return true;
    final current = now ?? DateTime.now();
    return current.difference(last).inDays >= 6;
  }
}
