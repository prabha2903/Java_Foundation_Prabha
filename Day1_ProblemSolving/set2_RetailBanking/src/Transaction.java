package Day1_ProblemSolving.set2_RetailBanking.src;

public class Transaction {
    private int txnId;
    private String accountId;
    private String type;
    private double amount;
    private String timestamp;

    public Transaction(int txnId, String accountId, String type, double amount, String timestamp) {
        this.txnId = txnId;
        this.accountId = accountId;
        this.type = type;
        this.amount = amount;
        this.timestamp = timestamp;
    }

    public int getTxnId() {
        return txnId;
    }

    public String getAccountId() {
        return accountId;
    }

    public String getType() {
        return type;
    }

    public double getAmount() {
        return amount;
    }

    public String getTimestamp() {
        return timestamp;
    }

    @Override
    public String toString() {
        return String.format("Txn{id=%d, acc='%s', type='%s', amt=%.2f, time='%s'}",
                txnId, accountId, type, amount, timestamp);
    }
}
