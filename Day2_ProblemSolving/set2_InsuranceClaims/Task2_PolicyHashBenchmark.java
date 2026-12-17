package Day2_ProblemSolving.set2_InsuranceClaims;

import java.util.*;

public class Task2_PolicyHashBenchmark {

    static class CustomHashTable {
        static class Entry {
            String policyId;
            String holderName;
            Entry next;

            Entry(String policyId, String holderName) {
                this.policyId = policyId;
                this.holderName = holderName;
            }
        }

        private Entry[] buckets;
        private int capacity;

        public CustomHashTable(int capacity) {
            this.capacity = capacity;
            this.buckets = new Entry[capacity];
        }

        private int getBucketIndex(String key) {
            return Math.abs(key.hashCode()) % capacity;
        }

        public void put(String key, String value) {
            int idx = getBucketIndex(key);
            Entry head = buckets[idx];
            while (head != null) {
                if (head.policyId.equals(key)) {
                    head.holderName = value;
                    return;
                }
                head = head.next;
            }
            Entry newEntry = new Entry(key, value);
            newEntry.next = buckets[idx];
            buckets[idx] = newEntry;
        }

        public String get(String key) {
            int idx = getBucketIndex(key);
            Entry head = buckets[idx];
            while (head != null) {
                if (head.policyId.equals(key))
                    return head.holderName;
                head = head.next;
            }
            return null;
        }

        public void printCollisionDemo() {
            for (int i = 0; i < capacity; i++) {
                if (buckets[i] != null && buckets[i].next != null) {
                    System.out.print("Collision at Bucket [" + i + "]: ");
                    Entry curr = buckets[i];
                    while (curr != null) {
                        System.out.print(curr.policyId + " -> ");
                        curr = curr.next;
                    }
                    System.out.println("null");
                    return;
                }
            }
        }
    }

    public static void main(String[] args) {
        System.out.println("--- DAY 2 SET 2 TASK 2: POLICY HASH TABLE VS HASHMAP ---");

        // 1. Small table (capacity 5) to demonstrate chaining collision
        CustomHashTable smallTable = new CustomHashTable(5);
        smallTable.put("POL-201", "Arun Kumar");
        smallTable.put("POL-202", "Priya Nair");
        smallTable.put("POL-206", "Karthik Raja");
        smallTable.printCollisionDemo();

        int n = 100_000;
        CustomHashTable customTable = new CustomHashTable(131_072);
        Map<String, String> builtInMap = new HashMap<>(131_072);

        for (int i = 0; i < n; i++) {
            String polId = "POL-" + i;
            String holder = "PolicyHolder_" + i;
            customTable.put(polId, holder);
            builtInMap.put(polId, holder);
        }

        String targetPolicy = "POL-99999";

        long t1 = System.nanoTime();
        String res1 = customTable.get(targetPolicy);
        long customTime = System.nanoTime() - t1;

        long t2 = System.nanoTime();
        String res2 = builtInMap.get(targetPolicy);
        long builtInTime = System.nanoTime() - t2;

        System.out.println("\nBenchmark (100,000 Policies Lookup for " + targetPolicy + "):");
        System.out.printf("Custom HashTable (Chaining) : %s | Time: %,d ns%n", res1, customTime);
        System.out.printf("Built-in Java HashMap       : %s | Time: %,d ns%n", res2, builtInTime);
    }
}

/*
 * OUTPUT
 * 
 * Collision at Bucket [0]: POL-206 -> POL-201 -> null
 * 
 * Benchmark (100,000 Policies Lookup for POL-99999):
 * Custom HashTable (Chaining) : PolicyHolder_99999 | Time: 63,500 ns
 * Built-in Java HashMap : PolicyHolder_99999 | Time: 47,300 ns
 */