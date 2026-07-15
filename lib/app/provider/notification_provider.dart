import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/network/notification_service.dart';
import 'package:promoter_ott/app/core/utils/sharepreferences.dart';
import 'package:promoter_ott/data/models/response/user_push_notification.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService _service;

  NotificationProvider({NotificationService? service})
      : _service = service ?? NotificationService();

  List<UserPushNotification> _notifications = [];
  bool _initialLoading = false;
  bool _pageLoading = false;
  bool _refreshing = false;
  String? _error;
  int _pageNo = 0;
  int _pageSize = 20;
  int _totalPages = 0;
  int _totalElements = 0;
  int _numberOfElements = 0;
  bool _first = true;
  bool _last = true;
  int _requestId = 0;

  List<UserPushNotification> get notifications =>
      List.unmodifiable(_notifications);
  bool get initialLoading => _initialLoading;
  bool get pageLoading => _pageLoading;
  bool get refreshing => _refreshing;
  String? get error => _error;
  int get pageNo => _pageNo;
  int get pageSize => _pageSize;
  int get totalPages => _totalPages;
  int get totalElements => _totalElements;
  int get numberOfElements => _numberOfElements;
  bool get first => _first;
  bool get last => _last;
  int get currentPageUnreadCount =>
      _notifications.where((item) => !item.isRead).length;

  Future<void> load({int? page, bool initial = false, bool refresh = false}) async {
    if (_initialLoading || _pageLoading || _refreshing) return;
    final targetPage = refresh ? 0 : page ?? _pageNo;
    if (targetPage < 0 || (targetPage >= _totalPages && _totalPages > 0)) return;
    final requestId = ++_requestId;

    if (initial || _notifications.isEmpty) {
      _initialLoading = true;
    } else if (refresh) {
      _refreshing = true;
    } else {
      _pageLoading = true;
    }
    _error = null;
    notifyListeners();

    try {
      final user = await LocalSharePreferences.localSharePreferences.getUser();
      if (user?.id == null || user!.id! <= 0) {
        throw const NotificationServiceException(
          'Your user profile is unavailable. Please sign in again.',
        );
      }
      final result = await _service.getUserPushNotifications(
        userId: user.id!,
        pageNo: targetPage,
        pageSize: _pageSize,
      );
      if (requestId != _requestId) return;

      _notifications = result.content;
      _pageNo = result.number;
      _totalPages = result.totalPages;
      _totalElements = result.totalElements;
      _numberOfElements = result.numberOfElements;
      _first = result.first;
      _last = result.last;
    } on NotificationServiceException catch (exception) {
      if (requestId != _requestId) return;
      _error = exception.message;
      if (initial) _notifications = [];
    } catch (_) {
      if (requestId != _requestId) return;
      _error = 'Unable to load notifications. Please try again.';
      if (initial) _notifications = [];
    } finally {
      if (requestId == _requestId) {
        _initialLoading = false;
        _pageLoading = false;
        _refreshing = false;
        notifyListeners();
      }
    }
  }

  Future<void> refresh() => load(refresh: true);

  Future<void> goToPage(int page) => load(page: page);

  Future<void> changePageSize(int size) async {
    if (size < 1 || size > 100 || _initialLoading || _pageLoading) return;
    _pageSize = size;
    _totalPages = 0;
    await load(page: 0, initial: true);
  }
}
