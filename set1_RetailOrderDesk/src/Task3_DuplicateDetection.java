package Day1_ProblemSolving.set1_RetailOrderDesk.src;

import java.util.*;

public class Task3_DuplicateDetection {

    public static List<Order> findDuplicates(List<Order> orders) {
        Set<String> seenSignatures = new HashSet<>();
        List<Order> duplicates = new ArrayList<>();

        for (Order order : orders) {
            String timestamp = String.valueOf(order.getCreatedAt());
            // Truncate timestamp to minute precision (e.g., "2026-12-17T10:15:30" ->
            // "2026-12-17T10:15")
            String minuteBucket = timestamp.length() >= 16 ? timestamp.substring(0, 16) : timestamp;
            String signature = order.getCustomerId() + "|" + order.getAmount() + "|" + minuteBucket;

            if (!seenSignatures.add(signature)) {
                duplicates.add(order);
            }
        }
        return duplicates;
    }

    public static void main(String[] args) {
        try {
            List<Order> orders = OrderLoader.loadOrders("orders.csv");

            long start = System.nanoTime();
            List<Order> duplicates = findDuplicates(orders);
            long end = System.nanoTime();

            System.out.println("--- DUPLICATE ORDER DETECTION ---");
            System.out.println("Total Orders Scanned : " + orders.size());
            System.out.println("Duplicates Flagged   : " + duplicates.size());
            System.out.printf("Execution Time       : %,d ns (%.2f ms)%n", (end - start), (end - start) / 1e6);

            System.out.println("\nFlagged Duplicates:");
            for (Order dup : duplicates) {
                System.out.println("  -> " + dup);
            }

            System.out.println("\nTime Complexity : O(n) average");
            System.out.println("Space Complexity: O(n) for the HashSet");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
