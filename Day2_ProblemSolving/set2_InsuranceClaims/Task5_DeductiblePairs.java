package Day2_ProblemSolving.set2_InsuranceClaims;

import java.util.*;

public class Task5_DeductiblePairs {

    public static List<String> findInvoicePairs(int[] sortedInvoices, int deductibleTarget) {
        List<String> pairs = new ArrayList<>();
        int left = 0;
        int right = sortedInvoices.length - 1;

        while (left < right) {
            int sum = sortedInvoices[left] + sortedInvoices[right];
            if (sum == deductibleTarget) {
                pairs.add("(" + sortedInvoices[left] + ", " + sortedInvoices[right] + ")");
                left++;
                right--;
                while (left < right && sortedInvoices[left] == sortedInvoices[left - 1])
                    left++;
                while (left < right && sortedInvoices[right] == sortedInvoices[right + 1])
                    right--;
            } else if (sum < deductibleTarget) {
                left++;
            } else {
                right--;
            }
        }
        return pairs;
    }

    public static void main(String[] args) {
        int[] sortedInvoices = { 1500, 2500, 3000, 4500, 5000, 5500, 7000, 7500, 8500 };
        int deductibleLimit = 10000;

        System.out.println("--- DAY 2 SET 2 TASK 5: DEDUCTIBLE PAIR FINDER (TWO POINTERS) ---");
        System.out.println("Sorted Medical Invoices : " + Arrays.toString(sortedInvoices));
        System.out.println("Deductible Target       : Rs. " + deductibleLimit);
        System.out.println("Matching Invoice Pairs  : " + findInvoicePairs(sortedInvoices, deductibleLimit));
    }
}

/*
 * OUTPUT
 * Sorted Medical Invoices : [1500, 2500, 3000, 4500, 5000, 5500, 7000, 7500,
 * 8500]
 * Deductible Target : Rs. 10000
 * Matching Invoice Pairs : [(1500, 8500), (2500, 7500), (3000, 7000), (4500,
 * 5500)]
 */