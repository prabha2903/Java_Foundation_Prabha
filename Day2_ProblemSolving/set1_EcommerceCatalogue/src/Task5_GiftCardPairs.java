package Day2_ProblemSolving.set1_EcommerceCatalogue.src;

import java.util.*;

public class Task5_GiftCardPairs {
    public static List<String> findPairs(int[] sortedOrders, int targetGiftCard) {
        List<String> pairs = new ArrayList<>();
        int left = 0;
        int right = sortedOrders.length - 1;

        while (left < right) {
            int sum = sortedOrders[left] + sortedOrders[right];
            if (sum == targetGiftCard) {
                pairs.add("(" + sortedOrders[left] + ", " + sortedOrders[right] + ")");
                left++;
                right--;
                while (left < right && sortedOrders[left] == sortedOrders[left - 1])
                    left++;
                while (left < right && sortedOrders[right] == sortedOrders[right + 1])
                    right--;
            } else if (sum < targetGiftCard) {
                left++;
            } else {
                right--;
            }
        }
        return pairs;
    }

    public static void main(String[] args) {
        int[] sortedOrderValues = { 250, 500, 750, 1000, 1250, 1500, 1750, 2000, 2250, 2500 };
        int giftCardAmount = 2500;

        System.out.println("--- DAY 2 SET 1 TASK 5: GIFT-CARD PAIR FINDER (TWO POINTERS) ---");
        System.out.println("Sorted Order Values : " + Arrays.toString(sortedOrderValues));
        System.out.println("Gift-Card Target    : Rs. " + giftCardAmount);
        System.out.println("Matching Pairs      : " + findPairs(sortedOrderValues, giftCardAmount));
    }
}

/*
 * OUTPUT
 * 
 * Sorted Order Values : [250, 500, 750, 1000, 1250, 1500, 1750, 2000, 2250,
 * 2500]
 * Gift-Card Target : Rs. 2500
 * Matching Pairs : [(250, 2250), (500, 2000), (750, 1750), (1000, 1500)]
 */