package Day1_ProblemSolving.set1_RetailOrderDesk.src;

import java.util.*;

public class Task4_StackAndQueue {
    static class CustomStack<T> {
        private static class Node<T> {
            T data;
            Node<T> next;

            Node(T data, Node<T> next) {
                this.data = data;
                this.next = next;
            }
        }

        private Node<T> top;

        public void push(T item) {
            top = new Node<>(item, top);
        }

        public T pop() {
            if (top == null)
                throw new EmptyStackException();
            T val = top.data;
            top = top.next;
            return val;
        }

        public boolean isEmpty() {
            return top == null;
        }
    }

    static class CustomQueue<T> {
        private static class Node<T> {
            T data;
            Node<T> next;

            Node(T data) {
                this.data = data;
            }
        }

        private Node<T> head, tail;

        public void enqueue(T item) {
            Node<T> node = new Node<>(item);
            if (tail != null)
                tail.next = node;
            tail = node;
            if (head == null)
                head = node;
        }

        public T dequeue() {
            if (head == null)
                throw new NoSuchElementException();
            T val = head.data;
            head = head.next;
            if (head == null)
                tail = null;
            return val;
        }

        public boolean isEmpty() {
            return head == null;
        }
    }

    public static void main(String[] args) {
        try {
            List<Order> orders = OrderLoader.loadOrders("orders.csv");

            System.out.println("--- STACK: UNDO LAST ORDER EDIT ---");
            CustomStack<String> customUndo = new CustomStack<>();
            customUndo.push("Edit 1 on Order " + orders.get(0).getOrderId() + ": Updated shipping address");
            customUndo.push("Edit 2 on Order " + orders.get(0).getOrderId() + ": Applied promo code");
            System.out.println("Custom Stack Undo   : " + customUndo.pop());

            Deque<String> builtInUndo = new ArrayDeque<>();
            builtInUndo.push("Edit 1 on Order #" + orders.get(0).getOrderId() + ": Updated shipping address");
            builtInUndo.push("Edit 2 on Order #" + orders.get(0).getOrderId() + ": Applied promo code");
            System.out.println("Built-in Stack Undo : " + builtInUndo.pop());

            System.out.println("\n--- QUEUE: WAREHOUSE DISPATCH LINE ---");
            CustomQueue<Order> customDispatch = new CustomQueue<>();
            Queue<Order> builtInDispatch = new ArrayDeque<>();

            for (int i = 0; i < Math.min(3, orders.size()); i++) {
                customDispatch.enqueue(orders.get(i));
                builtInDispatch.offer(orders.get(i));
            }

            System.out.println("Custom Queue Next Dispatch   : " + customDispatch.dequeue());
            System.out.println("Built-in Queue Next Dispatch : " + builtInDispatch.poll());

            System.out.println("\nComparison: Both achieve O(1) push/pop and enqueue/dequeue. " +
                    "Built-in ArrayDeque uses a resizable circular array, giving better CPU cache locality " +
                    "and lower garbage-collection overhead than pointer-based custom nodes.");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
