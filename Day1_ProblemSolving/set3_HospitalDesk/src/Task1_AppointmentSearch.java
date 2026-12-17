package Day1_ProblemSolving.set3_HospitalDesk.src;

import java.util.*;

public class Task1_AppointmentSearch {

    public static Appointment linearSearch(List<Appointment> list, int targetId) {
        for (Appointment a : list) {
            if (a.getAppointmentId() == targetId)
                return a;
        }
        return null;
    }

    public static Appointment binarySearch(List<Appointment> list, int targetId) {
        int low = 0, high = list.size() - 1;
        while (low <= high) {
            int mid = low + (high - low) / 2;
            int midId = list.get(mid).getAppointmentId();
            if (midId == targetId)
                return list.get(mid);
            else if (midId < targetId)
                low = mid + 1;
            else
                high = mid - 1;
        }
        return null;
    }

    public static void main(String[] args) {
        List<Appointment> appts = AppointmentLoader.loadAppointments("appointments.csv", 50_000);
        appts.sort(Comparator.comparingInt(Appointment::getAppointmentId));

        int targetId = appts.get(appts.size() - 1).getAppointmentId();

        long t1 = System.nanoTime();
        Appointment res1 = linearSearch(appts, targetId);
        long linearTime = System.nanoTime() - t1;

        long t2 = System.nanoTime();
        Appointment res2 = binarySearch(appts, targetId);
        long binaryTime = System.nanoTime() - t2;

        System.out.println("--- SET 3 TASK 1: APPOINTMENT SEARCH BENCHMARK ---");
        System.out.println("Found: " + res2);
        System.out.printf("Linear Search : %,d ns (%.4f ms)%n", linearTime, linearTime / 1e6);
        System.out.printf("Binary Search : %,d ns (%.4f ms)%n", binaryTime, binaryTime / 1e6);
    }
}
