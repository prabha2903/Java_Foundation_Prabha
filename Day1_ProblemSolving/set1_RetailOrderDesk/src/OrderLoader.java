
package Day1_ProblemSolving.set1_RetailOrderDesk.src;

import java.io.*;
import java.util.*;

public class OrderLoader {

    public static List<Order> loadOrders(String filename)
            throws IOException {

        List<Order> orders = new ArrayList<>();

        try (BufferedReader br = new BufferedReader(new FileReader(filename))) {

            String line;

            while ((line = br.readLine()) != null) {

                // Skip blank lines
                if (line.trim().isEmpty()) {
                    continue;
                }

                String[] data = line.split(",", -1);

                // Skip header
                if (data[0].trim().equalsIgnoreCase("orderId")) {
                    continue;
                }

                // Skip incomplete rows
                if (data.length != 4 ||
                        data[0].trim().isEmpty() ||
                        data[1].trim().isEmpty() ||
                        data[2].trim().isEmpty() ||
                        data[3].trim().isEmpty()) {

                    System.out.println("Skipping invalid row: " + line);
                    continue;
                }

                int orderId = Integer.parseInt(data[0].trim());
                int customerId = Integer.parseInt(data[1].trim());
                double amount = Double.parseDouble(data[2].trim());
                String createdAt = data[3].trim();

                orders.add(new Order(
                        orderId, customerId, amount, createdAt));
            }
        }

        System.out.println("Total orders loaded: " + orders.size());

        return orders;
    }
}
