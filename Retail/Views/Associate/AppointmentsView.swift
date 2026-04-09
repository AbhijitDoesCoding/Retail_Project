// AppointmentsView.swift
// Retail Store Management System — Sales Associate Tab

import SwiftUI

struct AppointmentsView: View {
    @Environment(\.appSession) private var session
    @State private var vm = AppointmentsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()
                VStack(spacing: 0) {
                    calendarStrip
                        .background(AppTheme.Colors.backgroundPrimary)
                        .shadow(color: AppTheme.Shadow.subtle.color, radius: 4, y: 2)

                    if vm.isLoading {
                        Spacer(); ProgressView().tint(AppTheme.Colors.accentBlue); Spacer()
                    } else if vm.appointmentsForSelectedDate.isEmpty {
                        Spacer()
                        EmptyStateView(sfSymbol: "calendar.badge.exclamationmark", title: "No Appointments",
                                       subtitle: "Nothing scheduled for this day.", actionLabel: "Add Appointment",
                                       onAction: { vm.showNewAppointmentSheet = true })
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: AppTheme.Spacing.sm) {
                                ForEach(vm.appointmentsForSelectedDate) { appt in
                                    AppointmentRow(appt: appt)
                                        .contextMenu {
                                            Button("Mark Confirmed") { vm.updateStatus(appt, status: .confirmed) }
                                            Button("Mark Completed") { vm.updateStatus(appt, status: .completed) }
                                            Button("Cancel", role: .destructive) { vm.updateStatus(appt, status: .cancelled) }
                                        }
                                }
                            }
                            .screenPadding().padding(.vertical, AppTheme.Spacing.md)
                        }
                    }
                }
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button { vm.showNewAppointmentSheet = true; HapticManager.light() } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 52, height: 52)
                                .background(AppTheme.Colors.accentBlue)
                                .clipShape(Circle())
                                .shadow(color: AppTheme.Colors.accentBlue.opacity(0.4), radius: 12, y: 4)
                        }
                        .padding(AppTheme.Spacing.lg)
                    }
                }
            }
            .navigationTitle("Appointments")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $vm.showNewAppointmentSheet) { NewAppointmentSheet(vm: vm) }
        }
        .task { await vm.load(associateId: session.currentUser?.id ?? "assoc-001") }
    }

    private var calendarStrip: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(vm.upcomingDates, id: \.self) { date in
                        DayCell(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: vm.selectedDate),
                            hasAppointments: vm.appointments.contains { Calendar.current.isDate($0.scheduledAt, inSameDayAs: date) }
                        ) {
                            withAnimation(.spring(response: 0.35)) { vm.selectedDate = date }
                            HapticManager.selection()
                        }
                        .id(date)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .onAppear { proxy.scrollTo(vm.selectedDate, anchor: .center) }
        }
    }
}

private struct DayCell: View {
    let date: Date; let isSelected: Bool; let hasAppointments: Bool; let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(date.dayOfWeekShort.uppercased()).font(AppTheme.Typography.micro)
                    .foregroundStyle(isSelected ? .white : AppTheme.Colors.textTertiary)
                Text(date.dayNumber).font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(isSelected ? .white : (date.isToday ? AppTheme.Colors.accentBlue : AppTheme.Colors.textPrimary))
                Circle().fill(hasAppointments ? (isSelected ? Color.white.opacity(0.6) : AppTheme.Colors.accentBlue) : Color.clear)
                    .frame(width: 5, height: 5)
            }
            .frame(width: 44, height: 66)
            .background(isSelected ? AppTheme.Colors.accentBlue : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .animation(.spring(response: 0.35), value: isSelected)
        }.buttonStyle(.plain)
    }
}

private struct AppointmentRow: View {
    let appt: AppointmentRecord
    var body: some View {
        RSMSCard(padding: AppTheme.Spacing.sm) {
            HStack(spacing: AppTheme.Spacing.md) {
                VStack(spacing: 2) {
                    Text(appt.scheduledAt.shortTimeString)
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundStyle(AppTheme.Colors.accentBlue)
                    Text("\(appt.durationMinutes)m").font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                }.frame(width: 44)
                RoundedRectangle(cornerRadius: 2).fill(appt.status.color.opacity(0.4)).frame(width: 3, height: 40)
                VStack(alignment: .leading, spacing: 3) {
                    Text(appt.clientName).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary)
                    Text(appt.appointmentType).font(AppTheme.Typography.caption).foregroundStyle(AppTheme.Colors.textSecondary)
                }
                Spacer()
                StatusBadge.appointmentStatus(appt.status)
            }
        }
    }
}

private struct NewAppointmentSheet: View {
    @Bindable var vm: AppointmentsViewModel
    var body: some View {
        NavigationStack {
            Form {
                Section("Client") { TextField("Client Name", text: $vm.newClientName) }
                Section("Details") {
                    Picker("Type", selection: $vm.newAppointmentType) {
                        ForEach(vm.appointmentTypes, id: \.self) { Text($0) }
                    }
                    DatePicker("Date & Time", selection: $vm.newAppointmentDate)
                }
                Section("Notes") {
                    TextField("Optional notes…", text: $vm.newAppointmentNotes, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }
            }
            .navigationTitle("New Appointment").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { vm.showNewAppointmentSheet = false }.foregroundStyle(AppTheme.Colors.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { vm.addAppointment() }.fontWeight(.semibold).foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
