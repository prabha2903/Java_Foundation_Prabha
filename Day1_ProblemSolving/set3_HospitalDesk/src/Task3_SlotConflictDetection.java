package Day1_ProblemSolving.set3_HospitalDesk.src;

import java.util.*;

public class Task3_SlotConflictDetection {

    public static List<Appointment> detectConflicts(List<Appointment> appts) {
        Set<String> bookedDoctorSlots = new HashSet<>();
        List<Appointment> conflicts = new ArrayList<>();

        for (Appointment a : appts) {
            String slotKey = a.getDoctorId() + "|" + a.getSlotTime();
            if (!bookedDoctorSlots.add(slotKey)) {
                conflicts.add(a);
            }
        }
        return conflicts;
    }

    public static void main(String[] args) {
        List<Appointment> appts = AppointmentLoader.loadAppointments("appointments.csv", 100);
        Appointment first = appts.get(0);
        appts.add(new Appointment(99999, "PAT-9999", first.getDoctorId(), 8, first.getSlotTime()));

        List<Appointment> conflicts = detectConflicts(appts);

        System.out.println("--- SET 3 TASK 3: DOUBLE-BOOKING CONFLICT DETECTION ---");
        System.out.println("Flagged Slot Conflicts: " + conflicts.size());
        for (Appointment c : conflicts) {
            System.out.println("  -> " + c);
        }
        System.out.println("Complexity: Time = O(n) average | Space = O(n)");
    }
}
