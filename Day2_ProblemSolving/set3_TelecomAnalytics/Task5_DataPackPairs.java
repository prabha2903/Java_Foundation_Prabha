package Day2_ProblemSolving.set3_TelecomAnalytics;

import java.util.*;

public class Task5_DataPackPairs {

    public static List<String> findDataPackPairs(int[] sortedPacksMB, int targetQuotaMB) {
        List<String> pairs = new ArrayList<>();
        int left = 0;
        int right = sortedPacksMB.length - 1;

        while (left < right) {
            int sum = sortedPacksMB[left] + sortedPacksMB[right];
            if (sum == targetQuotaMB) {
                pairs.add("(" + sortedPacksMB[left] + " MB, " + sortedPacksMB[right] + " MB)");
                left++;
                right--;
                while (left < right && sortedPacksMB[left] == sortedPacksMB[left - 1])
                    left++;
                while (left < right && sortedPacksMB[right] == sortedPacksMB[right + 1])
                    right--;
            } else if (sum < targetQuotaMB) {
                left++;
            } else {
                right--;
            }
        }
        return pairs;
    }

    public static void main(String[] args) {
        int[] sortedDataPacks = { 512, 1024, 1536, 2048, 2560, 3072, 3584, 4096 };
        int bonusQuotaMB = 4096;

        System.out.println("Sorted Data Packs (MB) : " + Arrays.toString(sortedDataPacks));
        System.out.println("Target Quota           : " + bonusQuotaMB + " MB (4 GB)");
        System.out.println("Matching Pack Pairs    : " + findDataPackPairs(sortedDataPacks, bonusQuotaMB));
    }
}

/*
 * OUTPUT
 * Sorted Data Packs (MB) : [512, 1024, 1536, 2048, 2560, 3072, 3584, 4096]
 * Target Quota : 4096 MB (4 GB)
 * Matching Pack Pairs : [(512 MB, 3584 MB), (1024 MB, 3072 MB), (1536 MB, 2560
 * MB)]
 */