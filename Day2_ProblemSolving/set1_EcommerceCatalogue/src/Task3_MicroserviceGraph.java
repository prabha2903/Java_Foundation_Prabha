package Day2_ProblemSolving.set1_EcommerceCatalogue.src;

import java.util.*;

public class Task3_MicroserviceGraph {
    static class ServiceGraph {
        private Map<String, List<String>> adj = new LinkedHashMap<>();

        public void addService(String service) {
            adj.putIfAbsent(service, new ArrayList<>());
        }

        public void addDependency(String prerequisite, String dependent) {
            addService(prerequisite);
            addService(dependent);
            adj.get(prerequisite).add(dependent);
        }

        public List<String> getDeploymentOrderBFS() {
            Map<String, Integer> inDegree = new HashMap<>();
            for (String node : adj.keySet())
                inDegree.put(node, 0);

            for (List<String> neighbors : adj.values()) {
                for (String next : neighbors) {
                    inDegree.put(next, inDegree.get(next) + 1);
                }
            }

            Queue<String> queue = new ArrayDeque<>();
            for (var entry : inDegree.entrySet()) {
                if (entry.getValue() == 0)
                    queue.offer(entry.getKey());
            }

            List<String> order = new ArrayList<>();
            while (!queue.isEmpty()) {
                String curr = queue.poll();
                order.add(curr);
                for (String next : adj.get(curr)) {
                    inDegree.put(next, inDegree.get(next) - 1);
                    if (inDegree.get(next) == 0)
                        queue.offer(next);
                }
            }
            return order.size() == adj.size() ? order : Collections.emptyList();
        }

        public boolean hasCircularDependencyDFS() {
            Map<String, Integer> state = new HashMap<>();
            for (String node : adj.keySet()) {
                if (state.getOrDefault(node, 0) == 0) {
                    if (dfsCycle(node, state))
                        return true;
                }
            }
            return false;
        }

        private boolean dfsCycle(String node, Map<String, Integer> state) {
            state.put(node, 1);
            for (String next : adj.get(node)) {
                int nextState = state.getOrDefault(next, 0);
                if (nextState == 1)
                    return true;
                if (nextState == 0 && dfsCycle(next, state))
                    return true;
            }
            state.put(node, 2);
            return false;
        }
    }

    public static void main(String[] args) {
        System.out.println("--- DAY 2 SET 1 TASK 3: MICROSERVICE DEPENDENCY GRAPH ---");
        ServiceGraph validGraph = new ServiceGraph();
        validGraph.addDependency("Auth", "Cart");
        validGraph.addDependency("Inventory", "Cart");
        validGraph.addDependency("Pricing", "Cart");
        validGraph.addDependency("Cart", "Checkout");
        validGraph.addDependency("Payment", "Checkout");

        System.out.println("Valid Graph Has Cycle (DFS) : " + validGraph.hasCircularDependencyDFS());
        System.out.println("Valid Deployment Order (BFS): " + validGraph.getDeploymentOrderBFS());
        validGraph.addDependency("Checkout", "Pricing");
        System.out.println("\nAfter adding circular edge (Checkout -> Pricing):");
        System.out.println("Broken Graph Has Cycle (DFS): " + validGraph.hasCircularDependencyDFS());
        System.out.println(
                "Deployment Order (BFS)      : " + validGraph.getDeploymentOrderBFS() + " (Empty = Blocked by cycle)");
    }
}

/*
 * OUPUT
 * 
 * Valid Graph Has Cycle (DFS) : false
 * Valid Deployment Order (BFS): [Payment, Auth, Pricing, Inventory, Cart,
 * Checkout]
 * 
 * After adding circular edge (Checkout -> Pricing):
 * Broken Graph Has Cycle (DFS): true
 * Deployment Order (BFS) : []
 */