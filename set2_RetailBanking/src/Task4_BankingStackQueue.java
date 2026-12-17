package Day1_ProblemSolving.set2_RetailBanking.src;

import java.util.*;

public class Task4_BankingStackQueue {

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
    }

    public static void main(String[] args) {
        List<Transaction> txns = TransactionLoader.loadTransactions("transactions.csv", 10);

        System.out.println("--- SET 2 TASK 4: CUSTOM VS BUILT-IN STACK & QUEUE ---");
        CustomStack<Transaction> customRollback = new CustomStack<>();
        Deque<Transaction> builtInRollback = new ArrayDeque<>();
        customRollback.push(txns.get(0));
        customRollback.push(txns.get(1));
        builtInRollback.push(txns.get(0));
        builtInRollback.push(txns.get(1));

        System.out.println("Custom Stack Rollback   : " + customRollback.pop());
        System.out.println("Built-in Stack Rollback : " + builtInRollback.pop());

        CustomQueue<Transaction> customClearing = new CustomQueue<>();
        Queue<Transaction> builtInClearing = new ArrayDeque<>();
        customClearing.enqueue(txns.get(0));
        customClearing.enqueue(txns.get(1));
        builtInClearing.offer(txns.get(0));
        builtInClearing.offer(txns.get(1));

        System.out.println("\nCustom Queue Clearing   : " + customClearing.dequeue());
        System.out.println("Built-in Queue Clearing : " + builtInClearing.poll());
    }
}
