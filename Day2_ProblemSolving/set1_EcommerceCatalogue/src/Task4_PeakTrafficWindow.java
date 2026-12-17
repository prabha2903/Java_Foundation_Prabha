package Day2_ProblemSolving.set1_EcommerceCatalogue.src;

import java.util.Random;

public class Task4_PeakTrafficWindow {

    public static void findBusiest3HourWindow(int[] requestsPerMin) {
        int windowSize = 180;
        long currentSum = 0;

        for (int i = 0; i < windowSize; i++) {
            currentSum += requestsPerMin[i];
        }

        long maxSum = currentSum;
        int bestStartMin = 0;

        for (int i = windowSize; i < requestsPerMin.length; i++) {
            currentSum += requestsPerMin[i] - requestsPerMin[i - windowSize];
            if (currentSum > maxSum) {
                maxSum = currentSum;
                bestStartMin = i - windowSize + 1;
            }
        }

        int startHour = bestStartMin / 60, startMin = bestStartMin % 60;
        int endTotal = bestStartMin + windowSize;
        int endHour = endTotal / 60, endMin = endTotal % 60;

        System.out.println("--- DAY 2 SET 1 TASK 4: BUSIEST 3-HOUR TRAFFIC WINDOW ---");
        System.out.printf("Peak 3-Hour Window : %02d:%02d to %02d:%02d%n", startHour, startMin, endHour, endMin);
        System.out.printf("Total Requests     : %,d requests (Avg: %.1f req/min)%n", maxSum, maxSum / 180.0);
    }

    public static void main(String[] args) {
        int[] traffic = new int[1440];
        Random rand = new Random(42);

        for (int m = 0; m < 1440; m++) {
            if (m >= 1140 && m < 1320) {
                traffic[m] = 800 + rand.nextInt(400);
            } else {
                traffic[m] = 150 + rand.nextInt(200);
            }
        }

        findBusiest3HourWindow(traffic);
    }
}

/*
 * OUTPUT
 * 
 * Peak 3-Hour Window : 19:00 to 22:00
 * Total Requests : 179,680 requests (Avg: 998.2 req/min)
 */
