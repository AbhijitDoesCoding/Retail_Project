// AppointmentsViewModel.swift
// Retail Store Management System

import SwiftUI
import Observation

@Observable
final class AppointmentsViewModel {
    var appointments: [AppointmentRecord] = []
    var selectedDate: Date = Date()
    var showNewAppointmentSheet = false
    var isLoading = false

    // New appointment form state
    var newClientName: String = ""
    var newAppointmentType: String = "Personal Shopping"
    var newAppointmentDate: Date = Date.todayAt(hour: 10)
    var newAppointmentNotes: String = ""

    let appointmentTypes = ["Personal Shopping", "Styling Session", "VIP Preview", "Jewellery Consultation", "Fragrance Discovery"]

    var appointmentsForSelectedDate: [AppointmentRecord] {
        appointments.filter { Calendar.current.isDate($0.scheduledAt, inSameDayAs: selectedDate) }
            .sorted { $0.scheduledAt < $1.scheduledAt }
    }

    var upcomingDates: [Date] {
        let today = Calendar.current.startOfDay(for: Date())
        return (0..<14).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }
    }

    private let mock = MockDataService.shared

    @MainActor
    func load(associateId: String = "assoc-001") async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 400_000_000)
        appointments = mock.appointments(associateId: associateId)
        isLoading = false
    }

    @MainActor
    func addAppointment() {
        let newAppt = AppointmentRecord(
            clientId: UUID().uuidString,
            clientName: newClientName.isEmpty ? "New Client" : newClientName,
            associateId: "assoc-001",
            scheduledAt: newAppointmentDate,
            appointmentType: newAppointmentType,
            notes: newAppointmentNotes,
            status: .scheduled
        )
        withAnimation(.spring(response: 0.4)) {
            appointments.append(newAppt)
        }
        showNewAppointmentSheet = false
        resetForm()
        HapticManager.success()
    }

    @MainActor
    func updateStatus(_ appt: AppointmentRecord, status: AppointmentStatus) {
        guard let idx = appointments.firstIndex(where: { $0.id == appt.id }) else { return }
        appointments[idx].status = status
        HapticManager.light()
    }

    private func resetForm() {
        newClientName = ""
        newAppointmentType = "Personal Shopping"
        newAppointmentDate = Date.todayAt(hour: 10)
        newAppointmentNotes = ""
    }
}
