package Day2_ProblemSolving.set3_TelecomAnalytics;

import java.util.*;

public class Task2_SubscriberHashBenchmark {

    static class CustomHashTable {
        static class Entry {
            String msisdn;
            String planName;
            Entry next;

            Entry(String msisdn, String planName) {
                this.msisdn = msisdn;
                this.planName = planName;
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
                if (head.msisdn.equals(key)) {
                    head.planName = value;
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
                if (head.msisdn.equals(key))
                    return head.planName;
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
                        System.out.print(curr.msisdn + " -> ");
                        curr = curr.next;
                    }
                    System.out.println("null");
                    return;
                }
            }
        }
    }

    public static void main(String[] args) {
        System.out.println("--- DAY 2 SET 3 TASK 2: SUBSCRIBER HASH TABLE VS HASHMAP ---");
        CustomHashTable smallTable = new CustomHashTable(5);
        smallTable.put("9840010001", "5G Unlimited");
        smallTable.put("9840010002", "Postpaid Gold");
        smallTable.put("9840010006", "Prepaid Data");
        smallTable.printCollisionDemo();
        int n = 100_000;
        CustomHashTable customTable = new CustomHashTable(131_072);
        Map<String, String> builtInMap = new HashMap<>(131_072);

        for (int i = 0; i < n; i++) {
            String phone = "9840" + String.format("%06d", i);
            String plan = "Plan_" + (i % 10);
            customTable.put(phone, plan);
            builtInMap.put(phone, plan);
        }

        String targetPhone = "9840099999";

        long t1 = System.nanoTime();
        String res1 = customTable.get(targetPhone);
        long customTime = System.nanoTime() - t1;

        long t2 = System.nanoTime();
        String res2 = builtInMap.get(targetPhone);
        long builtInTime = System.nanoTime() - t2;

        System.out.println("\nBenchmark (100,000 Subscribers Lookup for " + targetPhone + "):");
        System.out.printf("Custom HashTable (Chaining) : %s | Time: %,d ns%n", res1, customTime);
        System.out.printf("Built-in Java HashMap       : %s | Time: %,d ns%n", res2, builtInTime);
    }
}
/*
 * OUTPUT
 * 
 * Collision at Bucket [0]: 9840010006 -> 9840010001 -> null
 * 
 * Benchmark (100,000 Subscribers Lookup for 9840099999):
 * Custom HashTable (Chaining) : Plan_9 | Time: 33,300 ns
 * Built-in Java HashMap : Plan_9 | Time: 15,500 ns
 */