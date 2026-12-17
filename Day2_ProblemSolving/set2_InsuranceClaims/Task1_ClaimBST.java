package Day2_ProblemSolving.set2_InsuranceClaims;

public class Task1_ClaimBST {

    static class Node {
        double claimAmount;
        Node left, right;

        Node(double claimAmount) {
            this.claimAmount = claimAmount;
        }
    }

    static class ClaimBST {
        Node root;

        public void insert(double amount) {
            root = insertRec(root, amount);
        }

        private Node insertRec(Node root, double amount) {
            if (root == null)
                return new Node(amount);
            if (amount < root.claimAmount)
                root.left = insertRec(root.left, amount);
            else if (amount > root.claimAmount)
                root.right = insertRec(root.right, amount);
            return root;
        }

        public boolean search(double target) {
            return searchRec(root, target);
        }

        private boolean searchRec(Node root, double target) {
            if (root == null)
                return false;
            if (root.claimAmount == target)
                return true;
            return target < root.claimAmount ? searchRec(root.left, target) : searchRec(root.right, target);
        }

        public void inorder(Node node) {
            if (node == null)
                return;
            inorder(node.left);
            System.out.print(node.claimAmount + " | ");
            inorder(node.right);
        }

        public void preorder(Node node) {
            if (node == null)
                return;
            System.out.print(node.claimAmount + " | ");
            preorder(node.left);
            preorder(node.right);
        }

        public void postorder(Node node) {
            if (node == null)
                return;
            postorder(node.left);
            postorder(node.right);
            System.out.print(node.claimAmount + " | ");
        }
    }

    public static void main(String[] args) {
        ClaimBST bst = new ClaimBST();
        double[] claimAmounts = {
                50000, 25000, 75000, 12000, 35000,
                60000, 90000, 8000, 18000, 30000,
                42000, 55000, 68000, 82000, 110000
        };

        for (double amt : claimAmounts) {
            bst.insert(amt);
        }

        System.out.println("--- DAY 2 SET 2 TASK 1: CLAIM AMOUNT BST ---");
        System.out.println("Search Rs. 42000.0 : " + bst.search(42000));
        System.out.println("Search Rs. 99000.0 : " + bst.search(99000));

        System.out.println("\nInorder Traversal (Ascending Claim Amounts):");
        bst.inorder(bst.root);

        System.out.println("\n\nPreorder Traversal (Root -> Left -> Right):");
        bst.preorder(bst.root);

        System.out.println("\n\nPostorder Traversal (Left -> Right -> Root):");
        bst.postorder(bst.root);
        System.out.println();
    }
}

/*
 * OUTPUT
 * 
 * Search Rs. 42000.0 : true
 * Search Rs. 99000.0 : false
 * 
 * Inorder Traversal (Ascending Claim Amounts):
 * 8000.0 | 12000.0 | 18000.0 | 25000.0 | 30000.0 | 35000.0 | 42000.0 | 50000.0
 * | 55000.0 | 60000.0 | 68000.0 | 75000.0 | 82000.0 | 90000.0 | 110000.0 |
 * 
 * Preorder Traversal (Root -> Left -> Right):
 * 50000.0 | 25000.0 | 12000.0 | 8000.0 | 18000.0 | 35000.0 | 30000.0 | 42000.0
 * | 75000.0 | 60000.0 | 55000.0 | 68000.0 | 90000.0 | 82000.0 | 110000.0 |
 * 
 * Postorder Traversal (Left -> Right -> Root):
 * 8000.0 | 18000.0 | 12000.0 | 30000.0 | 42000.0 | 35000.0 | 25000.0 | 55000.0
 * | 68000.0 | 60000.0 | 82000.0 | 110000.0 | 90000.0 | 75000.0 | 50000.0 |
 */