package Day2_ProblemSolving.set3_TelecomAnalytics;

import java.util.*;

public class Task3_NetworkRoutingGraph {

    static class NetworkGraph {
        private Map<String, List<String>> adj = new LinkedHashMap<>();

        public void addNode(String node) {
            adj.putIfAbsent(node, new ArrayList<>());
        }

        public void addDependency(String prerequisite, String dependent) {
            addNode(prerequisite);
            addNode(dependent);
            adj.get(prerequisite).add(dependent);
        }

        public List<String> getProvisioningOrderBFS() {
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

        public boolean hasRoutingLoopDFS() {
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
        NetworkGraph network = new NetworkGraph();
        network.addDependency("Core_Backbone", "Regional_Switch");
        network.addDependency("Regional_Switch", "Metro_Hub");
        network.addDependency("Metro_Hub", "Cell_Tower_A");
        network.addDependency("Metro_Hub", "Cell_Tower_B");
        network.addDependency("Cell_Tower_A", "Edge_Gateway");

        System.out.println("Valid Network Has Loop (DFS)   : " + network.hasRoutingLoopDFS());
        System.out.println("Valid Provisioning Order (BFS) : " + network.getProvisioningOrderBFS());

        network.addDependency("Edge_Gateway", "Metro_Hub");
        System.out.println("\nAfter adding circular link (Edge_Gateway -> Metro_Hub):");
        System.out.println("Broken Network Has Loop (DFS)  : " + network.hasRoutingLoopDFS());
        System.out
                .println("Provisioning Order (BFS) : " + network.getProvisioningOrderBFS() + " (Empty = Routing Loop)");
    }
}
/*
 * OUTPUT
 * Valid Network Has Loop (DFS) : false
 * Valid Provisioning Order (BFS) : [Core_Backbone, Regional_Switch, Metro_Hub,
 * Cell_Tower_A, Cell_Tower_B, Edge_Gateway]
 * 
 * After adding circular link (Edge_Gateway -> Metro_Hub):
 * Broken Network Has Loop (DFS) : true
 * Provisioning Order (BFS) : []
 */