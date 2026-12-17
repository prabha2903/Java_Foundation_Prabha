package Day1_ProblemSolving.set2_RetailBanking.src;

import java.util.*;

public class Task1_TxnSearch {
    public static Transaction linearSearch(List<Transaction> txns, int targetId) {
        for (Transaction t : txns) {
            if (t.getTxnId() == targetId)
                return t;
        }
        return null;
    }

    public static Transaction binarySearch(List<Transaction> txns, int targetId) {
        int low = 0, high = txns.size() - 1;
        while (low <= high) {
            int mid = low + (high - low) / 2;
            int midId = txns.get(mid).getTxnId();
            if (midId == targetId)
                return txns.get(mid);
            else if (midId < targetId)
                low = mid + 1;
            else
                high = mid - 1;
        }
        return null;
    }

    public static void main(String[] args) {
        List<Transaction> txns = TransactionLoader.loadTransactions("transactions.csv", 50_000);
        txns.sort(Comparator.comparingInt(Transaction::getTxnId));

        int targetId = txns.get(txns.size() - 1).getTxnId(); // Worst-case last element

        long t1 = System.nanoTime();
        Transaction res1 = linearSearch(txns, targetId);
        long linearTime = System.nanoTime() - t1;

        long t2 = System.nanoTime();
        Transaction res2 = binarySearch(txns, targetId);
        long binaryTime = System.nanoTime() - t2;

        System.out.println("--- SET 2 TASK 1: TRANSACTION SEARCH BENCHMARK ---");
        System.out.println("Found: " + res2);
        System.out.printf("Linear Search : %,d ns (%.4f ms)%n", linearTime, linearTime / 1e6);
        System.out.printf("Binary Search : %,d ns (%.4f ms)%n", binaryTime, binaryTime / 1e6);
    }
}
