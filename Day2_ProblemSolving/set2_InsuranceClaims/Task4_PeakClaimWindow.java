package Day2_ProblemSolving.set2_InsuranceClaims;

import java.util.Random;

public class Task4_PeakClaimWindow {
    public static void findPeak7DayWindow(int[] dailyClaims) {
        int windowSize = 7;
        int currentSum = 0;

        for (int i = 0; i < windowSize; i++) {
            currentSum += dailyClaims[i];
        }

        int maxSum = currentSum;
        int bestStartDay = 0;

        for (int i = windowSize; i < dailyClaims.length; i++) {
            currentSum += dailyClaims[i] - dailyClaims[i - windowSize];
            if (currentSum > maxSum) {
                maxSum = currentSum;
                bestStartDay = i - windowSize + 1;
            }
        }

        System.out.println("--- DAY 2 SET 2 TASK 4: PEAK 7-DAY CLAIM SURGE WINDOW ---");
        System.out.printf("Peak 7-Day Window : Day %d to Day %d%n", bestStartDay + 1, bestStartDay + windowSize);
        System.out.printf("Total Claims      : %,d claims (Avg: %.1f claims/day)%n", maxSum, maxSum / 7.0);
    }

    public static void main(String[] args) {
        int[] dailyClaims = new int[90];
        Random rand = new Random(42);

        for (int day = 0; day < 90; day++) {
            if (day >= 45 && day <= 51) {
                dailyClaims[day] = 450 + rand.nextInt(150);
            } else {
                dailyClaims[day] = 80 + rand.nextInt(70);
            }
        }

        findPeak7DayWindow(dailyClaims);
    }
}

/*
 * OUTPUT
 * 
 * Peak 7-Day Window : Day 46 to Day 52
 * Total Claims : 3,509 claims (Avg: 501.3 claims/day)
 */
