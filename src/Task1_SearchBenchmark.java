package Day1_ProblemSolving.set1_RetailOrderDesk.src;

import java.util.*;

public class Task1_SearchBenchmark {
    public static Order linearSearch(
            List<Order> orders, int targetId) {

        for (Order order : orders) {

            if (order.getOrderId() == targetId) {
                return order;
            }
        }
        return null;
    }

    public static Order binarySearch(
            List<Order> orders, int targetId) {

        int low = 0;
        int high = orders.size() - 1;
        while (low <= high) {
            int mid = low + (high - low) / 2;
            int currentId = orders.get(mid).getOrderId();

            if (currentId == targetId) {
                return orders.get(mid);
            } else if (currentId < targetId) {
                low = mid + 1;
            }

            else {
                high = mid - 1;
            }
        }
        return null;
    }

    public static void main(String[] args) {

        try {
            List<Order> orders = OrderLoader.loadOrders("orders.csv");
            orders.sort(
                    Comparator.comparingInt(Order::getOrderId));

            int targetId = 1008;
            long start1 = System.nanoTime();

            Order result1 = linearSearch(orders, targetId);
            long end1 = System.nanoTime();
            long start2 = System.nanoTime();

            Order result2 = binarySearch(orders, targetId);

            long end2 = System.nanoTime();

            System.out.println("LINEAR SEARCH");
            System.out.println(result1);
            System.out.println("Time: " + (end1 - start1) + " ns");

            System.out.println();
            System.out.println("BINARY SEARCH");
            System.out.println(result2);
            System.out.println("Time: " + (end2 - start2) + " ns");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
