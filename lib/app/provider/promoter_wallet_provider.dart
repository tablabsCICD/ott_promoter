import 'package:flutter/material.dart';
import 'package:promoter_ott/app/core/network/promoter_wallet_service.dart';

class PromoterWalletProvider extends ChangeNotifier {
  PromoterWalletProvider({PromoterWalletService? service}) : _service = service ?? PromoterWalletService();
  final PromoterWalletService _service;
  WalletSummary? summary;
  RevenueAnalytics? analytics;
  WalletPageResult<RevenueRecord>? revenueHistory;
  WalletPageResult<WithdrawalRecord>? withdrawalHistory;
  bool isSummaryLoading = false, isAnalyticsLoading = false, isRevenueLoading = false, isWithdrawalLoading = false, isSubmittingWithdrawal = false;
  String? summaryError, analyticsError, revenueError, withdrawalError;

  Future<void> loadOverview() async { await Future.wait([loadSummary(), loadAnalytics()]); }
  Future<void> loadSummary() async { isSummaryLoading = true; summaryError = null; notifyListeners(); try { summary = await _service.getWalletSummary(); } catch (e) { summaryError = _message(e); } finally { isSummaryLoading = false; notifyListeners(); } }
  Future<void> loadAnalytics() async { isAnalyticsLoading = true; analyticsError = null; notifyListeners(); try { analytics = await _service.getRevenueAnalytics(); } catch (e) { analyticsError = _message(e); } finally { isAnalyticsLoading = false; notifyListeners(); } }
  Future<void> loadRevenueHistory({int page = 0, int size = 10, String search = '', DateTime? fromDate, DateTime? toDate, String? status}) async { isRevenueLoading = true; revenueError = null; notifyListeners(); try { revenueHistory = await _service.getRevenueHistory(page: page, size: size, search: search, fromDate: fromDate, toDate: toDate, status: status); } catch (e) { revenueError = _message(e); } finally { isRevenueLoading = false; notifyListeners(); } }
  Future<void> loadWithdrawalHistory({int page = 0, int size = 10, String search = '', String? status}) async { isWithdrawalLoading = true; withdrawalError = null; notifyListeners(); try { withdrawalHistory = await _service.getWithdrawalHistory(page: page, size: size, search: search, status: status); } catch (e) { withdrawalError = _message(e); } finally { isWithdrawalLoading = false; notifyListeners(); } }
  Future<String> submitWithdrawal(double amount) async { isSubmittingWithdrawal = true; notifyListeners(); try { return await _service.submitWithdrawal(amount); } finally { isSubmittingWithdrawal = false; notifyListeners(); } }
  String _message(Object error) => error is WalletApiException ? error.message : 'Something went wrong. Please try again.';
}
