package Day1_ProblemSolving.set3_HospitalDesk.src;

import java.util.*;

public class Task2_TriageSorting {
    public static void bubbleSortDesc(List<Appointment> list, boolean trace) {
        int n = list.size();
        for (int i = 0; i < n - 1; i++) {
            for (int j = 0; j < n - i - 1; j++) {
                if (list.get(j).getUrgencyScore() < list.get(j + 1).getUrgencyScore()) {
                    Collections.swap(list, j, j + 1);
                }
            }
            if (trace && i < 3) {
                System.out.println("Bubble Sort Pass " + (i + 1) + ": " + extractScores(list));
            }
        }
    }

    private static int mergeStep = 0;

    public static void mergeSortDesc(List<Appointment> list, boolean trace) {
        if (list.size() <= 1)
            return;
        int mid = list.size() / 2;
        List<Appointment> left = new ArrayList<>(list.subList(0, mid));
        List<Appointment> right = new ArrayList<>(list.subList(mid, list.size()));

        mergeSortDesc(left, trace);
        mergeSortDesc(right, trace);
        merge(list, left, right, trace);
    }

    private static void merge(List<Appointment> result, List<Appointment> left, List<Appointment> right,
            boolean trace) {
        int i = 0, j = 0, k = 0;
        while (i < left.size() && j < right.size()) {
            if (left.get(i).getUrgencyScore() >= right.get(j).getUrgencyScore()) {
                result.set(k++, left.get(i++));
            } else {
                result.set(k++, right.get(j++));
            }
        }
        while (i < left.size())
            result.set(k++, left.get(i++));
        while (j < right.size())
            result.set(k++, right.get(j++));

        mergeStep++;
        if (trace && mergeStep <= 3) {
            System.out.println("Merge Step " + mergeStep + " (sublist): " + extractScores(result));
        }
    }

    private static List<Integer> extractScores(List<Appointment> list) {
        List<Integer> scores = new ArrayList<>();
        for (Appointment a : list)
            scores.add(a.getUrgencyScore());
        return scores;
    }

    public static void main(String[] args) {
        List<Appointment> allAppts = AppointmentLoader.loadAppointments("appointments.csv", 10_000);

        System.out.println("--- TRACE FIRST 3 PASSES (SAMPLE) ---");
        List<Appointment> sample = new ArrayList<>(allAppts.subList(0, Math.min(5, allAppts.size())));
        System.out.println("Initial Urgency Scores: " + extractScores(sample));
        bubbleSortDesc(new ArrayList<>(sample), true);
        System.out.println();
        mergeStep = 0;
        mergeSortDesc(new ArrayList<>(sample), true);

        List<Appointment> l1 = new ArrayList<>(allAppts);
        List<Appointment> l2 = new ArrayList<>(allAppts);
        List<Appointment> l3 = new ArrayList<>(allAppts);

        long t1 = System.nanoTime();
        bubbleSortDesc(l1, false);
        long timeBubble = System.nanoTime() - t1;

        long t2 = System.nanoTime();
        mergeSortDesc(l2, false);
        long timeMerge = System.nanoTime() - t2;

        long t3 = System.nanoTime();
        l3.sort(Comparator.comparingInt(Appointment::getUrgencyScore).reversed());
        long timeBuiltIn = System.nanoTime() - t3;

        System.out.println("\n--- SET 3 TASK 2: SORT BENCHMARK (10,000 RECORDS) ---");
        System.out.printf("Bubble Sort O(n^2)   : %.2f ms%n", timeBubble / 1e6);
        System.out.printf("Merge Sort O(n log n): %.2f ms%n", timeMerge / 1e6);
        System.out.printf("Built-in Sort        : %.2f ms%n", timeBuiltIn / 1e6);
    }
}
