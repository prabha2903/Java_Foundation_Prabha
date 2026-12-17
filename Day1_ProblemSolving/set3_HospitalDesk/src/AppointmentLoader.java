package Day1_ProblemSolving.set3_HospitalDesk.src;

import java.io.*;
import java.util.*;

public class AppointmentLoader {
    public static List<Appointment> loadAppointments(String filename, int fallbackCount) {
        List<Appointment> list = new ArrayList<>();
        File file = new File(filename);
        if (file.exists()) {
            try (BufferedReader br = new BufferedReader(new FileReader(file))) {
                String line = br.readLine(); // skip header
                while ((line = br.readLine()) != null) {
                    String[] p = line.split(",");
                    list.add(new Appointment(
                            Integer.parseInt(p[0].trim()),
                            p[1].trim(),
                            p[2].trim(),
                            Integer.parseInt(p[3].trim()),
                            p[4].trim()));
                }
                return list;
            } catch (Exception e) {
                System.out.println("CSV read error, generating synthetic appointments...");
            }
        }
        Random rand = new Random(42);
        for (int i = 1; i <= fallbackCount; i++) {
            String pat = "PAT-" + (1000 + (i % 5000));
            String doc = "DOC-" + (10 + (i % 50));
            int urgency = 1 + rand.nextInt(10);
            String slot = String.format("2026-12-17T%02d:%02d", 9 + (i / 60) % 8, i % 60);
            list.add(new Appointment(20000 + i, pat, doc, urgency, slot));
        }
        return list;
    }
}
