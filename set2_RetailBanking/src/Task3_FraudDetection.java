package Day1_ProblemSolving.set2_RetailBanking.src;

import java.util.*;

public class Task3_FraudDetection {

    public static List<Transaction> flagSuspiciousDuplicates(List<Transaction> txns) {
        Set<String> seen = new HashSet<>();
        List<Transaction> flagged = new ArrayList<>();

        for (Transaction t : txns) {
            String time = t.getTimestamp();
            String minuteBucket = time.length() >= 16 ? time.substring(0, 16) : time;
            String key = t.getAccountId() + "|" + t.getType() + "|" + t.getAmount() + "|" + minuteBucket;

            if (!seen.add(key)) {
                flagged.add(t);
            }
        }
        return flagged;
    }

    public static void main(String[] args) {
        List<Transaction> txns = TransactionLoader.loadTransactions("transactions.csv", 100);
        Transaction first = txns.get(0);
        txns.add(
                new Transaction(99999, first.getAccountId(), first.getType(), first.getAmount(), first.getTimestamp()));

        List<Transaction> suspicious = flagSuspiciousDuplicates(txns);

        System.out.println("--- SET 2 TASK 3: SUSPICIOUS DUPLICATE DETECTION ---");
        System.out.println("Flagged Transactions: " + suspicious.size());
        for (Transaction s : suspicious) {
            System.out.println("  -> " + s);
        }
        System.out.println("Complexity: Time = O(n) average | Space = O(n)");
    }
}
