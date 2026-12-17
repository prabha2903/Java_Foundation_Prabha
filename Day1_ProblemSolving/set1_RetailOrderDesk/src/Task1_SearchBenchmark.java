
package Day1_ProblemSolving.set1_RetailOrderDesk.src;

import java.util.*;

public class Task1_SearchBenchmark {
    public static Order linearSearch(List<Order> orders, int targetId) {
        int comparisons = 0;
        for (Order order : orders) {
            comparisons++;
            if (order.getOrderId() == targetId) {
                System.out.println("Linear Comparisons: " + comparisons);
                return order;
            }
        }

        System.out.println("Linear Comparisons: " + comparisons);
        return null;
    }

    public static Order binarySearch(
            List<Order> orders, int targetId) {

        int low = 0;
        int high = orders.size() - 1;
        int comparisons = 0;

        while (low <= high) {

            int mid = low + (high - low) / 2;
            int currentId = orders.get(mid).getOrderId();

            comparisons++;

            if (currentId == targetId) {
                System.out.println("Binary Comparisons: " + comparisons);
                return orders.get(mid);
            }

            else if (currentId < targetId) {
                low = mid + 1;
            }

            else {
                high = mid - 1;
            }
        }
        System.out.println("Binary Comparisons: " + comparisons);
        return null;
    }

    public static void main(String[] args) {

        try {
            List<Order> orders = OrderLoader.loadOrders("orders.csv");

            orders.sort(Comparator.comparingInt(Order::getOrderId));

            int targetId = 1008;
            System.out.println("LINEAR SEARCH");
            Order result1 = linearSearch(orders, targetId);
            System.out.println("Result: " + result1);

            System.out.println();
            System.out.println("BINARY SEARCH");
            Order result2 = binarySearch(orders, targetId);
            System.out.println("Result: " + result2);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
