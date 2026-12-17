package Day1_ProblemSolving.set3_HospitalDesk.src;

import java.util.*;

public class Task4_HospitalStackQueue {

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
        List<Appointment> appts = AppointmentLoader.loadAppointments("appointments.csv", 10);

        System.out.println("--- SET 3 TASK 4: CUSTOM VS BUILT-IN STACK & QUEUE ---");
        CustomStack<String> customUndo = new CustomStack<>();
        Deque<String> builtInUndo = new ArrayDeque<>();
        customUndo.push("Rescheduled Appt #" + appts.get(0).getAppointmentId() + " to 11:00 AM");
        customUndo.push("Reassigned Appt #" + appts.get(0).getAppointmentId() + " to DOC-15");
        builtInUndo.push("Rescheduled Appt #" + appts.get(0).getAppointmentId() + " to 11:00 AM");
        builtInUndo.push("Reassigned Appt #" + appts.get(0).getAppointmentId() + " to DOC-15");

        System.out.println("Custom Stack Undo   : " + customUndo.pop());
        System.out.println("Built-in Stack Undo : " + builtInUndo.pop());
        CustomQueue<Appointment> customWaiting = new CustomQueue<>();
        Queue<Appointment> builtInWaiting = new ArrayDeque<>();
        customWaiting.enqueue(appts.get(0));
        customWaiting.enqueue(appts.get(1));
        builtInWaiting.offer(appts.get(0));
        builtInWaiting.offer(appts.get(1));

        System.out.println("\nCustom Queue Next Patient   : " + customWaiting.dequeue());
        System.out.println("Built-in Queue Next Patient : " + builtInWaiting.poll());
    }
}
