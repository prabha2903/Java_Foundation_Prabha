package Day1_ProblemSolving.set3_HospitalDesk.src;

public class Appointment {
    private int appointmentId;
    private String patientId;
    private String doctorId;
    private int urgencyScore;
    private String slotTime;

    public Appointment(int appointmentId, String patientId, String doctorId, int urgencyScore, String slotTime) {
        this.appointmentId = appointmentId;
        this.patientId = patientId;
        this.doctorId = doctorId;
        this.urgencyScore = urgencyScore;
        this.slotTime = slotTime;
    }

    public int getAppointmentId() {
        return appointmentId;
    }

    public String getPatientId() {
        return patientId;
    }

    public String getDoctorId() {
        return doctorId;
    }

    public int getUrgencyScore() {
        return urgencyScore;
    }

    public String getSlotTime() {
        return slotTime;
    }

    @Override
    public String toString() {
        return String.format("Appt{id=%d, pat='%s', doc='%s', urgency=%d, slot='%s'}",
                appointmentId, patientId, doctorId, urgencyScore, slotTime);
    }
}
