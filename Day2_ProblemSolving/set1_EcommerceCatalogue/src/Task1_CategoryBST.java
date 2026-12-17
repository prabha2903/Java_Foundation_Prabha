package Day2_ProblemSolving.set1_EcommerceCatalogue.src;

public class Task1_CategoryBST {

    static class Node {
        String category;
        Node left, right;

        Node(String category) {
            this.category = category;
        }
    }

    static class CategoryBST {
        Node root;

        public void insert(String category) {
            root = insertRec(root, category);
        }

        private Node insertRec(Node root, String category) {
            if (root == null)
                return new Node(category);
            int cmp = category.compareToIgnoreCase(root.category);
            if (cmp < 0)
                root.left = insertRec(root.left, category);
            else if (cmp > 0)
                root.right = insertRec(root.right, category);
            return root;
        }

        public boolean search(String target) {
            return searchRec(root, target);
        }

        private boolean searchRec(Node root, String target) {
            if (root == null)
                return false;
            int cmp = target.compareToIgnoreCase(root.category);
            if (cmp == 0)
                return true;
            return cmp < 0 ? searchRec(root.left, target) : searchRec(root.right, target);
        }

        public void inorder(Node node) {
            if (node == null)
                return;
            inorder(node.left);
            System.out.print(node.category + " | ");
            inorder(node.right);
        }

        public void preorder(Node node) {
            if (node == null)
                return;
            System.out.print(node.category + " | ");
            preorder(node.left);
            preorder(node.right);
        }

        public void postorder(Node node) {
            if (node == null)
                return;
            postorder(node.left);
            postorder(node.right);
            System.out.print(node.category + " | ");
        }
    }

    public static void main(String[] args) {
        CategoryBST bst = new CategoryBST();
        String[] categories = {
                "Electronics", "Apparel", "Home", "Books", "Beauty",
                "Sports", "Toys", "Automotive", "Grocery", "Furniture",
                "Jewelry", "Footwear", "Stationery", "Garden", "Pets"
        };

        for (String c : categories) {
            bst.insert(c);
        }

        System.out.println("--- DAY 2 SET 1 TASK 1: PRODUCT CATEGORY BST ---");
        System.out.println("Search 'Laptops' : " + bst.search("Laptops"));
        System.out.println("Search 'Sports'  : " + bst.search("Sports"));

        System.out.println("\nInorder Traversal (Sorted Alphabetically):");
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
 * Search 'Laptops' : false
 * Search 'Sports' : true
 * 
 * Inorder Traversal (Sorted Alphabetically):
 * Apparel | Automotive | Beauty | Books | Electronics | Footwear | Furniture |
 * Garden | Grocery | Home | Jewelry | Pets | Sports | Stationery | Toys |
 * 
 * Preorder Traversal (Root -> Left -> Right):
 * Electronics | Apparel | Books | Beauty | Automotive | Home | Grocery |
 * Furniture | Footwear | Garden | Sports | Jewelry | Pets | Toys | Stationery |
 * 
 * Postorder Traversal (Left -> Right -> Root):
 * Automotive | Beauty | Books | Apparel | Footwear | Garden | Furniture |
 * Grocery | Pets | Jewelry | Stationery | Toys | Sports | Home | Electronics |
 * 
 */