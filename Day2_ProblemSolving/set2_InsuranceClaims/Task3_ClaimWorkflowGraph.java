package Day2_ProblemSolving.set2_InsuranceClaims;

import java.util.*;

public class Task3_ClaimWorkflowGraph {
    static class WorkflowGraph {
        private Map<String, List<String>> adj = new LinkedHashMap<>();

        public void addStage(String stage) {
            adj.putIfAbsent(stage, new ArrayList<>());
        }

        public void addDependency(String prerequisite, String dependent) {
            addStage(prerequisite);
            addStage(dependent);
            adj.get(prerequisite).add(dependent);
        }

        public List<String> getApprovalSequenceBFS() {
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
        System.out.println("--- DAY 2 SET 2 TASK 3: CLAIM APPROVAL WORKFLOW GRAPH ---");
        WorkflowGraph workflow = new WorkflowGraph();
        workflow.addDependency("FNOL_Intake", "Document_Check");
        workflow.addDependency("Document_Check", "Adjuster_Review");
        workflow.addDependency("Document_Check", "Fraud_Audit");
        workflow.addDependency("Adjuster_Review", "Final_Payout");
        workflow.addDependency("Fraud_Audit", "Final_Payout");

        System.out.println("Valid Workflow Has Cycle (DFS) : " + workflow.hasCircularDependencyDFS());
        System.out.println("Valid Approval Sequence (BFS)  : " + workflow.getApprovalSequenceBFS());

        workflow.addDependency("Final_Payout", "Document_Check");
        System.out.println("\nAfter adding circular edge (Final_Payout -> Document_Check):");
        System.out.println("Broken Workflow Has Cycle (DFS): " + workflow.hasCircularDependencyDFS());
        System.out.println(
                "Approval Sequence (BFS)        : " + workflow.getApprovalSequenceBFS() + " (Empty = Deadlock)");
    }
}

/*
 * OUTPUT
 * Valid Workflow Has Cycle (DFS) : false
 * Valid Approval Sequence (BFS) : [FNOL_Intake, Document_Check,
 * Adjuster_Review, Fraud_Audit, Final_Payout]
 * 
 * After adding circular edge (Final_Payout -> Document_Check):
 * Broken Workflow Has Cycle (DFS): true
 * Approval Sequence (BFS) : []
 */