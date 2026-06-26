import 'dart:async';

import 'package:flutter/material.dart';
import 'package:promoter_ott/app/provider/promoter_wallet_provider.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/revenue_analytics.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/revenue_history.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/wallet_summary.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/withdrawal_card.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/withdrawal_history.dart';
import 'package:promoter_ott/device/utils/ResponsiveWidget.dart';
import 'package:provider/provider.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});
  @override State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  String _revenueSearch = '', _revenueStatus = 'ALL', _withdrawalSearch = '', _withdrawalStatus = 'ALL';
  DateTimeRange? _dateRange;
  Timer? _revenueTimer, _withdrawalTimer;
  @override void initState() { super.initState(); WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll()); }
  @override void dispose() { _revenueTimer?.cancel(); _withdrawalTimer?.cancel(); super.dispose(); }
  Future<void> _loadAll() async { final p = context.read<PromoterWalletProvider>(); await Future.wait([p.loadOverview(), _loadRevenue(), _loadWithdrawals()]); }
  Future<void> _loadRevenue({int page = 0}) => context.read<PromoterWalletProvider>().loadRevenueHistory(page: page, search: _revenueSearch, fromDate: _dateRange?.start, toDate: _dateRange?.end, status: _revenueStatus == 'ALL' ? null : _revenueStatus);
  Future<void> _loadWithdrawals({int page = 0}) => context.read<PromoterWalletProvider>().loadWithdrawalHistory(page: page, search: _withdrawalSearch, status: _withdrawalStatus == 'ALL' ? null : _withdrawalStatus);
  @override Widget build(BuildContext context) { final provider = context.watch<PromoterWalletProvider>(); final theme = Theme.of(context); final isMobile = ResponsiveWidget.isMobile(context); return Scaffold(backgroundColor: theme.scaffoldBackgroundColor, body: RefreshIndicator(onRefresh: _loadAll, child: SingleChildScrollView(physics: const AlwaysScrollableScrollPhysics(), padding: EdgeInsets.fromLTRB(12, isMobile ? 8 : 12, 12, 30), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Text('Wallet', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: theme.primaryColor))), IconButton(tooltip: 'Refresh wallet', onPressed: _loadAll, icon: Icon(Icons.refresh, color: theme.primaryColor))]), const SizedBox(height: 8),
    WalletSummarySection(summary: provider.summary, isLoading: provider.isSummaryLoading, error: provider.summaryError, onRetry: provider.loadSummary), const SizedBox(height: 12),
    RevenueAnalyticsSection(analytics: provider.analytics, isLoading: provider.isAnalyticsLoading, error: provider.analyticsError, onRetry: provider.loadAnalytics), const SizedBox(height: 12),
    RevenueHistorySection(result: provider.revenueHistory, isLoading: provider.isRevenueLoading, error: provider.revenueError, status: _revenueStatus, dateRange: _dateRange, onRetry: _loadRevenue, onSearch: (value) { _revenueSearch = value; _revenueTimer?.cancel(); _revenueTimer = Timer(const Duration(milliseconds: 450), _loadRevenue); }, onStatus: (value) { setState(() => _revenueStatus = value); _loadRevenue(); }, onDateRange: (value) { setState(() => _dateRange = value); _loadRevenue(); }, onPage: (page) => _loadRevenue(page: page)), const SizedBox(height: 12),
    WithdrawalCard(availableBalance: provider.summary?.walletBalance ?? 0, isSubmitting: provider.isSubmittingWithdrawal, onSubmit: (amount) async { final message = await provider.submitWithdrawal(amount); await Future.wait([provider.loadSummary(), _loadWithdrawals(page: 0)]); return message; }), const SizedBox(height: 12),
    WithdrawalHistorySection(result: provider.withdrawalHistory, isLoading: provider.isWithdrawalLoading, error: provider.withdrawalError, status: _withdrawalStatus, onRetry: _loadWithdrawals, onSearch: (value) { _withdrawalSearch = value; _withdrawalTimer?.cancel(); _withdrawalTimer = Timer(const Duration(milliseconds: 450), _loadWithdrawals); }, onStatus: (value) { setState(() => _withdrawalStatus = value); _loadWithdrawals(); }, onPage: (page) => _loadWithdrawals(page: page)),
  ])))); }
}
