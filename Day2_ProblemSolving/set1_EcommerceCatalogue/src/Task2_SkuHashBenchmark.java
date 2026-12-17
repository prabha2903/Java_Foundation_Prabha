package Day2_ProblemSolving.set1_EcommerceCatalogue.src;

import java.util.*;

public class Task2_SkuHashBenchmark {

    static class CustomHashTable {
        static class Entry {
            String key;
            String value;
            Entry next;

            Entry(String key, String value) {
                this.key = key;
                this.value = value;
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
                if (head.key.equals(key)) {
                    head.value = value;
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
                if (head.key.equals(key))
                    return head.value;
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
                        System.out.print(curr.key + " -> ");
                        curr = curr.next;
                    }
                    System.out.println("null");
                    return;
                }
            }
        }
    }

    public static void main(String[] args) {
        System.out.println("--- DAY 2 SET 1 TASK 2: SKU HASH TABLE VS HASHMAP ---");

        CustomHashTable smallTable = new CustomHashTable(5);
        smallTable.put("SKU-101", "Wireless Mouse");
        smallTable.put("SKU-102", "Mechanical Keyboard");
        smallTable.put("SKU-106", "USB-C Hub"); // Forces collision on small bucket array
        smallTable.printCollisionDemo();

        int n = 100_000;
        CustomHashTable customTable = new CustomHashTable(131_072);
        Map<String, String> builtInMap = new HashMap<>(131_072);

        for (int i = 0; i < n; i++) {
            String sku = "SKU-" + i;
            String product = "Product_" + i;
            customTable.put(sku, product);
            builtInMap.put(sku, product);
        }

        String targetSku = "SKU-99999";

        long t1 = System.nanoTime();
        String res1 = customTable.get(targetSku);
        long customTime = System.nanoTime() - t1;

        long t2 = System.nanoTime();
        String res2 = builtInMap.get(targetSku);
        long builtInTime = System.nanoTime() - t2;

        System.out.println("\nBenchmark (100,000 SKUs Lookup for " + targetSku + "):");
        System.out.printf("Custom HashTable (Chaining) : %s | Time: %,d ns%n", res1, customTime);
        System.out.printf("Built-in Java HashMap       : %s | Time: %,d ns%n", res2, builtInTime);
    }
}

/*
 * OUTPUT
 * 
 * Collision at Bucket [4]: SKU-106 -> SKU-101 -> null
 * 
 * Benchmark (100,000 SKUs Lookup for SKU-99999):
 * Custom HashTable (Chaining) : Product_99999 | Time: 98,100 ns
 * Built-in Java HashMap : Product_99999 | Time: 80,300 ns
 */