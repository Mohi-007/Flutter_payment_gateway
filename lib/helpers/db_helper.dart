import '../models/transaction_model.dart';

class DBHelper {
  // Private in-memory transaction storage
  static final List<TransactionModel> _transactions = [];

  /// Save transaction after successful payment
  static void save(TransactionModel txn) {
    _transactions.add(txn);

    // Console log (acts like DB log)
    print("=================================");
    print("💰 TRANSACTION SUCCESSFUL");
    print("App        : ${txn.app}");
    print("Name       : ${txn.senderName}");
    print("Phone      : ${txn.phone}");
    print("Amount     : ₹${txn.amount}");
    print("Txn ID     : ${txn.txnId}");
    print("Time       : ${txn.time}");
    print("=================================");
  }

  /// Get full transaction history (latest first)
  static List<TransactionModel> getHistory() {
    return List.unmodifiable(_transactions.reversed);
  }

  /// Clear all transactions
  static void clearHistory() {
    _transactions.clear();
    print("🧹 Transaction history cleared");
  }

  /// Delete a single transaction by txnId
  static void deleteById(String txnId) {
    _transactions.removeWhere((t) => t.txnId == txnId);
    print("🗑️ Transaction $txnId deleted");
  }

  /// Check if history exists
  static bool hasTransactions() {
    return _transactions.isNotEmpty;
  }
}
