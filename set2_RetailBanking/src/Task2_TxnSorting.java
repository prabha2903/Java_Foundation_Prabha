package Day1_ProblemSolving.set2_RetailBanking.src;

import java.util.*;

public class Task2_TxnSorting {
    public static void insertionSortDesc(List<Transaction> list, boolean trace) {
        for (int i = 1; i < list.size(); i++) {
            Transaction key = list.get(i);
            int j = i - 1;
            while (j >= 0 && list.get(j).getAmount() < key.getAmount()) {
                list.set(j + 1, list.get(j));
                j--;
            }
            list.set(j + 1, key);
            if (trace && i <= 3) {
                System.out.println("Insertion Pass " + i + ": " + extractAmounts(list));
            }
        }
    }

    private static int partitionCount = 0;

    public static void quickSortDesc(List<Transaction> list, int low, int high, boolean trace) {
        if (low < high) {
            int pi = partition(list, low, high, trace);
            quickSortDesc(list, low, pi - 1, trace);
            quickSortDesc(list, pi + 1, high, trace);
        }
    }

    private static int partition(List<Transaction> list, int low, int high, boolean trace) {
        double pivot = list.get(high).getAmount();
        int i = low - 1;
        for (int j = low; j < high; j++) {
            if (list.get(j).getAmount() >= pivot) {
                i++;
                Collections.swap(list, i, j);
            }
        }
        Collections.swap(list, i + 1, high);
        partitionCount++;
        if (trace && partitionCount <= 3) {
            System.out.println("QuickSort Partition " + partitionCount + ": " + extractAmounts(list));
        }
        return i + 1;
    }

    private static List<Double> extractAmounts(List<Transaction> list) {
        List<Double> res = new ArrayList<>();
        for (Transaction t : list)
            res.add(t.getAmount());
        return res;
    }

    public static void main(String[] args) {
        List<Transaction> allTxns = TransactionLoader.loadTransactions("transactions.csv", 10_000);
        System.out.println("--- TRACE FIRST 3 PASSES (SAMPLE) ---");
        List<Transaction> sample = new ArrayList<>(allTxns.subList(0, Math.min(5, allTxns.size())));
        System.out.println("Initial: " + extractAmounts(sample));
        insertionSortDesc(new ArrayList<>(sample), true);
        System.out.println();
        partitionCount = 0;
        quickSortDesc(new ArrayList<>(sample), 0, sample.size() - 1, true);

        List<Transaction> l1 = new ArrayList<>(allTxns);
        List<Transaction> l2 = new ArrayList<>(allTxns);
        List<Transaction> l3 = new ArrayList<>(allTxns);

        long t1 = System.nanoTime();
        insertionSortDesc(l1, false);
        long timeIns = System.nanoTime() - t1;

        long t2 = System.nanoTime();
        quickSortDesc(l2, 0, l2.size() - 1, false);
        long timeQuick = System.nanoTime() - t2;

        long t3 = System.nanoTime();
        l3.sort(Comparator.comparingDouble(Transaction::getAmount).reversed());
        long timeBuiltIn = System.nanoTime() - t3;

        System.out.println("\n--- SET 2 TASK 2: SORT BENCHMARK (10,000 RECORDS) ---");
        System.out.printf("Insertion Sort O(n^2)   : %.2f ms%n", timeIns / 1e6);
        System.out.printf("Quick Sort O(n log n)   : %.2f ms%n", timeQuick / 1e6);
        System.out.printf("Built-in Sort           : %.2f ms%n", timeBuiltIn / 1e6);
    }
}
