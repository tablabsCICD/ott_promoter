import 'package:flutter/material.dart';
import 'package:promoter_ott/app/widgets/show_toast.dart';
import 'package:promoter_ott/app/ui/pages/promoter_wallet/components/wallet_ui.dart';

class WithdrawalCard extends StatefulWidget {
  final double availableBalance;
  final bool isSubmitting;
  final Future<String> Function(double) onSubmit;
  const WithdrawalCard(
      {super.key,
      required this.availableBalance,
      required this.isSubmitting,
      required this.onSubmit});
  @override
  State<WithdrawalCard> createState() => _WithdrawalCardState();
}

class _WithdrawalCardState extends State<WithdrawalCard> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return walletSection(
        theme: theme,
        title: 'Withdraw Funds',
        child: Form(
            key: _formKey,
            child: LayoutBuilder(
                builder: (_, box) => Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        children: [
                          _readonly(
                              theme,
                              'Available Balance',
                              walletCurrency.format(widget.availableBalance),
                              Icons.account_balance_wallet_outlined,
                              box),
                          _readonly(
                              theme,
                              'Bank Account Details',
                              'Validated at request time',
                              Icons.account_balance_outlined,
                              box),
                          SizedBox(
                              width: _width(box),
                              child: TextFormField(
                                  controller: _amount,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  decoration: walletInputDecoration(
                                    theme,
                                    label: 'Withdrawal Amount',
                                  ).copyWith(prefixText: '₹ '),
                                  validator: _validate)),
                          FilledButton.icon(
                              onPressed: widget.isSubmitting ? null : _request,
                              icon: widget.isSubmitting
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : const Icon(Icons.send_rounded),
                              label: Text(widget.isSubmitting
                                  ? 'Submitting...'
                                  : 'Withdraw'),
                              style: FilledButton.styleFrom(
                                minimumSize: Size(
                                  box.maxWidth < 650 ? box.maxWidth : 130,
                                  48,
                                ),
                              )),
                        ]))));
  }

  double _width(BoxConstraints box) => box.maxWidth < 650 ? box.maxWidth : 245;
  Widget _readonly(ThemeData theme, String label, String value, IconData icon,
          BoxConstraints box) =>
      SizedBox(
          width: _width(box),
          child: InputDecorator(
              decoration: InputDecoration(
                  labelText: label,
                  prefixIcon: Icon(
                    icon,
                    color: theme.canvasColor,
                  ),
                  border: const OutlineInputBorder()),
              child: Text(value, style: TextStyle(color: theme.canvasColor))));
  String? _validate(String? value) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null) return 'Amount is required';
    if (amount <= 0) return 'Amount must be greater than zero';
    if (amount > widget.availableBalance) {
      return 'Amount cannot exceed available balance';
    }
    return null;
  }

  Future<void> _request() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amount.text.trim());
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
                title: const Text('Confirm withdrawal'),
                content: Text(
                    'Submit a withdrawal request for ${walletCurrency.format(amount)}?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Confirm'))
                ]));
    if (confirmed != true || !mounted) return;
    try {
      final message = await widget.onSubmit(amount);
      if (mounted) {
        _amount.clear();
        showToast(message);
      }
    } catch (e) {
      if (mounted) showToast('$e');
    }
  }
}
