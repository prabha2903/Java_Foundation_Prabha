package Day2_ProblemSolving.set3_TelecomAnalytics;

import java.util.Random;

public class Task4_PeakBandwidthWindow {

    public static void findPeak15MinWindow(int[] callsPerMin) {
        int windowSize = 15;
        int currentSum = 0;
        for (int i = 0; i < windowSize; i++) {
            currentSum += callsPerMin[i];
        }

        int maxSum = currentSum;
        int bestStartMin = 0;

        for (int i = windowSize; i < callsPerMin.length; i++) {
            currentSum += callsPerMin[i] - callsPerMin[i - windowSize];
            if (currentSum > maxSum) {
                maxSum = currentSum;
                bestStartMin = i - windowSize + 1;
            }
        }

        int startHour = bestStartMin / 60, startMin = bestStartMin % 60;
        int endTotal = bestStartMin + windowSize;
        int endHour = endTotal / 60, endMin = endTotal % 60;

        System.out.printf("Peak 15-Min Window : %02d:%02d to %02d:%02d%n", startHour, startMin, endHour, endMin);
        System.out.printf("Total Calls        : %,d calls (Avg: %.1f calls/min)%n", maxSum, maxSum / 15.0);
    }

    public static void main(String[] args) {
        int[] callsPerMin = new int[1440];
        Random rand = new Random(42);

        for (int m = 0; m < 1440; m++) {
            if (m >= 1200 && m < 1215) {
                callsPerMin[m] = 1800 + rand.nextInt(400);
            } else {
                callsPerMin[m] = 300 + rand.nextInt(250);
            }
        }

        findPeak15MinWindow(callsPerMin);
    }
}

/*
 * OUTPUT
 * Peak 15-Min Window : 20:00 to 20:15
 * Total Calls : 29,894 calls (Avg: 1992.9 calls/min)
 */