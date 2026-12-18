package Day2_ProblemSolving.set3_TelecomAnalytics;

public class Task1_TowerBST {

    static class Node {
        int towerId;
        Node left, right;

        Node(int towerId) {
            this.towerId = towerId;
        }
    }

    static class TowerBST {
        Node root;

        public void insert(int id) {
            root = insertRec(root, id);
        }

        private Node insertRec(Node root, int id) {
            if (root == null)
                return new Node(id);
            if (id < root.towerId)
                root.left = insertRec(root.left, id);
            else if (id > root.towerId)
                root.right = insertRec(root.right, id);
            return root;
        }

        public boolean search(int target) {
            return searchRec(root, target);
        }

        private boolean searchRec(Node root, int target) {
            if (root == null)
                return false;
            if (root.towerId == target)
                return true;
            return target < root.towerId ? searchRec(root.left, target) : searchRec(root.right, target);
        }

        public void inorder(Node node) {
            if (node == null)
                return;
            inorder(node.left);
            System.out.print(node.towerId + " | ");
            inorder(node.right);
        }

        public void preorder(Node node) {
            if (node == null)
                return;
            System.out.print(node.towerId + " | ");
            preorder(node.left);
            preorder(node.right);
        }

        public void postorder(Node node) {
            if (node == null)
                return;
            postorder(node.left);
            postorder(node.right);
            System.out.print(node.towerId + " | ");
        }
    }

    public static void main(String[] args) {
        TowerBST bst = new TowerBST();
        int[] towerIds = {
                500, 250, 750, 120, 350,
                600, 900, 80, 180, 300,
                420, 550, 680, 820, 950
        };

        for (int id : towerIds) {
            bst.insert(id);
        }
        System.out.println("Search Tower 420 : " + bst.search(420));
        System.out.println("Search Tower 999 : " + bst.search(999));

        System.out.println("\nInorder Traversal (Ascending Tower IDs):");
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
 * Search Tower 420 : true
 * Search Tower 999 : false
 * 
 * Inorder Traversal (Ascending Tower IDs):
 * 80 | 120 | 180 | 250 | 300 | 350 | 420 | 500 | 550 | 600 | 680 | 750 | 820 |
 * 900 | 950 |
 * 
 * Preorder Traversal (Root -> Left -> Right):
 * 500 | 250 | 120 | 80 | 180 | 350 | 300 | 420 | 750 | 600 | 550 | 680 | 900 |
 * 820 | 950 |
 * 
 * Postorder Traversal (Left -> Right -> Root):
 * 80 | 180 | 120 | 300 | 420 | 350 | 250 | 550 | 680 | 600 | 820 | 950 | 900 |
 * 750 | 500 |
 */