package Day1_ProblemSolving.set3_HospitalDesk.src;

import java.util.*;

public class Task5_HospitalBillingChange {

    public static List<Integer> minUnitsGreedy(int target, int[] units) {
        List<Integer> result = new ArrayList<>();
        for (int u : units) {
            while (target >= u) {
                target -= u;
                result.add(u);
            }
        }
        return target == 0 ? result : Collections.emptyList();
    }

    public static List<Integer> minUnitsDP(int target, int[] units) {
        int[] dp = new int[target + 1];
        int[] parent = new int[target + 1];
        Arrays.fill(dp, target + 1);
        dp[0] = 0;

        for (int i = 1; i <= target; i++) {
            for (int u : units) {
                if (u <= i && dp[i - u] + 1 < dp[i]) {
                    dp[i] = dp[i - u] + 1;
                    parent[i] = u;
                }
            }
        }
        if (dp[target] > target)
            return Collections.emptyList();

        List<Integer> result = new ArrayList<>();
        for (int curr = target; curr > 0; curr -= parent[curr]) {
            result.add(parent[curr]);
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println("--- SET 3 TASK 5: BILLING CHANGE / PACK SIZE (GREEDY VS DP) ---");
        int[] standardCurrency = { 500, 200, 100, 50, 20, 10, 5, 2, 1 };
        int balanceRefund = 345;
        System.out.println("Standard Refund Rs. " + balanceRefund + " (Greedy): "
                + minUnitsGreedy(balanceRefund, standardCurrency));

        // Counterexample: Tablet blister pack sizes {10, 7, 1} for a 14-tablet
        // prescription
        int[] packSizes = { 10, 7, 1 };
        int prescribedTablets = 14;
        List<Integer> greedyRes = minUnitsGreedy(prescribedTablets, packSizes);
        List<Integer> dpRes = minUnitsDP(prescribedTablets, packSizes);

        System.out.println("\nCounterexample Pack Sizes: [10, 7, 1] for 14 Tablets");
        System.out.println("Greedy (" + greedyRes.size() + " packs): " + greedyRes + " -> SUBOPTIMAL");
        System.out.println("DP     (" + dpRes.size() + " packs): " + dpRes + " -> OPTIMAL");
    }
}
