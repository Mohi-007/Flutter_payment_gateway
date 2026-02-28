class TransactionModel {
  final String txnId;
  final String senderName;
  final String phone;
  final String receiver;
  final String amount;
  final String app;
  final DateTime time;

  TransactionModel({
    required this.txnId,
    required this.senderName,
    required this.phone,
    required this.receiver,
    required this.amount,
    required this.app,
    required this.time,
  });
}
