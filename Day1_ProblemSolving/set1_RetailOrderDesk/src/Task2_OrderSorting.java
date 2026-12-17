package Day1_ProblemSolving.set1_RetailOrderDesk.src;

import java.util.*;

public class Task2_OrderSorting {
    public static void selectionSortDesc(List<Order> list, boolean trace) {
        int n = list.size();
        for (int i = 0; i < n - 1; i++) {
            int maxIdx = i;
            for (int j = i + 1; j < n; j++) {
                if (list.get(j).getAmount() > list.get(maxIdx).getAmount()) {
                    maxIdx = j;
                }
            }
            Collections.swap(list, i, maxIdx);

            if (trace && i < 3) {
                System.out.println("Selection Sort Pass " + (i + 1) + ": " + extractAmounts(list));
            }
        }
    }

    private static int mergePassCount = 0;

    public static void mergeSortDesc(List<Order> list, boolean trace) {
        if (list.size() <= 1)
            return;

        int mid = list.size() / 2;
        List<Order> left = new ArrayList<>(list.subList(0, mid));
        List<Order> right = new ArrayList<>(list.subList(mid, list.size()));

        mergeSortDesc(left, trace);
        mergeSortDesc(right, trace);
        merge(list, left, right, trace);
    }

    private static void merge(List<Order> result, List<Order> left, List<Order> right, boolean trace) {
        int i = 0, j = 0, k = 0;

        while (i < left.size() && j < right.size()) {
            if (left.get(i).getAmount() >= right.get(j).getAmount()) {
                result.set(k++, left.get(i++));
            } else {
                result.set(k++, right.get(j++));
            }
        }

        while (i < left.size())
            result.set(k++, left.get(i++));
        while (j < right.size())
            result.set(k++, right.get(j++));

        mergePassCount++;
        if (trace && mergePassCount <= 3) {
            System.out.println("Merge Step " + mergePassCount + " (sublist): " + extractAmounts(result));
        }
    }

    private static List<Double> extractAmounts(List<Order> list) {
        List<Double> amounts = new ArrayList<>();
        for (Order o : list) {
            amounts.add(o.getAmount());
        }
        return amounts;
    }

    public static void main(String[] args) {
        try {
            List<Order> allOrders = OrderLoader.loadOrders("orders.csv");
            System.out.println("--- TRACE FIRST 3 PASSES (FIRST 5 ORDERS) ---");
            List<Order> sample = allOrders.subList(0, Math.min(5, allOrders.size()));
            System.out.println("Initial Amounts: " + extractAmounts(sample));

            selectionSortDesc(new ArrayList<>(sample), true);
            System.out.println();

            mergePassCount = 0;
            mergeSortDesc(new ArrayList<>(sample), true);
            int limit = Math.min(10_000, allOrders.size());
            List<Order> subset = allOrders.subList(0, limit);

            List<Order> list1 = new ArrayList<>(subset);
            List<Order> list2 = new ArrayList<>(subset);
            List<Order> list3 = new ArrayList<>(subset);

            long t1 = System.nanoTime();
            selectionSortDesc(list1, false);
            long timeSelection = System.nanoTime() - t1;

            long t2 = System.nanoTime();
            mergeSortDesc(list2, false);
            long timeMerge = System.nanoTime() - t2;

            long t3 = System.nanoTime();
            list3.sort(Comparator.comparingDouble(Order::getAmount).reversed());
            long timeBuiltIn = System.nanoTime() - t3;

            System.out.println("\n--- SORT BENCHMARK (" + limit + " RECORDS) ---");
            System.out.printf("Selection Sort O(n^2) : %,d ns (%.2f ms)%n", timeSelection, timeSelection / 1e6);
            System.out.printf("Merge Sort O(n log n) : %,d ns (%.2f ms)%n", timeMerge, timeMerge / 1e6);
            System.out.printf("Built-in Sort         : %,d ns (%.2f ms)%n", timeBuiltIn, timeBuiltIn / 1e6);

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
