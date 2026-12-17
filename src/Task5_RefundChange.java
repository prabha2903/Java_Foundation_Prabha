package Day1_ProblemSolving.set1_RetailOrderDesk.src;

import java.util.*;

public class Task5_RefundChange {
    public static List<Integer> minCoinsGreedy(int amount, int[] denominations) {
        List<Integer> result = new ArrayList<>();
        for (int coin : denominations) {
            while (amount >= coin) {
                amount -= coin;
                result.add(coin);
            }
        }
        return amount == 0 ? result : Collections.emptyList();
    }

    public static List<Integer> minCoinsDP(int amount, int[] denominations) {
        int[] dp = new int[amount + 1];
        int[] parentCoin = new int[amount + 1];
        Arrays.fill(dp, amount + 1);
        dp[0] = 0;

        for (int i = 1; i <= amount; i++) {
            for (int coin : denominations) {
                if (coin <= i && dp[i - coin] + 1 < dp[i]) {
                    dp[i] = dp[i - coin] + 1;
                    parentCoin[i] = coin;
                }
            }
        }

        if (dp[amount] > amount)
            return Collections.emptyList();

        List<Integer> result = new ArrayList<>();
        int curr = amount;
        while (curr > 0) {
            result.add(parentCoin[curr]);
            curr -= parentCoin[curr];
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println("--- REFUND CHANGE: GREEDY VS. DYNAMIC PROGRAMMING ---");
        int[] standardDenominations = { 500, 200, 100, 50, 20, 10, 5, 2, 1 };
        int refundAmount = 688;
        List<Integer> standardResult = minCoinsGreedy(refundAmount, standardDenominations);

        System.out.println("Standard INR Denominations: " + Arrays.toString(standardDenominations));
        System.out.println("Refund Amount: Rs. " + refundAmount);
        System.out.println("Greedy Notes/Coins (" + standardResult.size() + " notes/coins): " + standardResult);
        int[] nonCanonical = { 4, 3, 1 };
        int trickyRefund = 6;

        List<Integer> greedyTricky = minCoinsGreedy(trickyRefund, nonCanonical);
        List<Integer> dpTricky = minCoinsDP(trickyRefund, nonCanonical);

        System.out.println("\nCounterexample Denominations: [4, 3, 1] for Refund = Rs. " + trickyRefund);
        System.out.println("Greedy Result (" + greedyTricky.size() + " coins) : " + greedyTricky + " -> SUBOPTIMAL");
        System.out.println("DP Result     (" + dpTricky.size() + " coins) : " + dpTricky + " -> OPTIMAL");
    }
}
