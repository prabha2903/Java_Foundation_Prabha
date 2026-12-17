package Day1_ProblemSolving.set2_RetailBanking.src;

import java.util.*;

public class Task5_ATMCashDispense {

    public static List<Integer> dispenseGreedy(int amount, int[] notes) {
        List<Integer> result = new ArrayList<>();
        for (int note : notes) {
            while (amount >= note) {
                amount -= note;
                result.add(note);
            }
        }
        return amount == 0 ? result : Collections.emptyList();
    }

    public static List<Integer> dispenseDP(int amount, int[] notes) {
        int[] dp = new int[amount + 1];
        int[] parent = new int[amount + 1];
        Arrays.fill(dp, amount + 1);
        dp[0] = 0;

        for (int i = 1; i <= amount; i++) {
            for (int note : notes) {
                if (note <= i && dp[i - note] + 1 < dp[i]) {
                    dp[i] = dp[i - note] + 1;
                    parent[i] = note;
                }
            }
        }
        if (dp[amount] > amount)
            return Collections.emptyList();

        List<Integer> result = new ArrayList<>();
        for (int curr = amount; curr > 0; curr -= parent[curr]) {
            result.add(parent[curr]);
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println("--- SET 2 TASK 5: ATM CASH DISPENSING (GREEDY VS DP) ---");
        int[] atmNotes = { 2000, 500, 200, 100 };
        int withdraw = 3800;
        System.out
                .println("Standard ATM Notes for Rs. " + withdraw + " (Greedy): " + dispenseGreedy(withdraw, atmNotes));
        int[] limitedNotes = { 500, 400, 100 };
        int target = 800;
        List<Integer> greedyRes = dispenseGreedy(target, limitedNotes);
        List<Integer> dpRes = dispenseDP(target, limitedNotes);

        System.out.println("\nCounterexample Notes: [500, 400, 100] for Withdrawal = Rs. " + target);
        System.out.println("Greedy (" + greedyRes.size() + " notes): " + greedyRes + " -> SUBOPTIMAL");
        System.out.println("DP     (" + dpRes.size() + " notes): " + dpRes + " -> OPTIMAL");
    }
}
