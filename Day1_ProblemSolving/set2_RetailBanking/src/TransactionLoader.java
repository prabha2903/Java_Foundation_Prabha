package Day1_ProblemSolving.set2_RetailBanking.src;

import java.io.*;
import java.util.*;

public class TransactionLoader {
    public static List<Transaction> loadTransactions(String filename, int fallbackCount) {
        List<Transaction> list = new ArrayList<>();
        File file = new File(filename);
        if (file.exists()) {
            try (BufferedReader br = new BufferedReader(new FileReader(file))) {
                String line = br.readLine(); // skip header
                while ((line = br.readLine()) != null) {
                    String[] p = line.split(",");
                    list.add(new Transaction(
                            Integer.parseInt(p[0].trim()),
                            p[1].trim(),
                            p[2].trim(),
                            Double.parseDouble(p[3].trim()),
                            p[4].trim()));
                }
                return list;
            } catch (Exception e) {
                System.out.println("CSV read error, using synthetic data...");
            }
        }
        Random rand = new Random(42);
        for (int i = 1; i <= fallbackCount; i++) {
            String acc = "ACC-" + (1000 + (i % 500));
            String type = (i % 3 == 0) ? "DEBIT" : "CREDIT";
            double amt = Math.round((50 + rand.nextDouble() * 50000) * 100.0) / 100.0;
            String time = String.format("2026-12-17T10:%02d:%02d", (i / 60) % 60, i % 60);
            list.add(new Transaction(10000 + i, acc, type, amt, time));
        }
        return list;
    }
}
