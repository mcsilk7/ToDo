import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/task.dart';
import '../theme/app_colors.dart';

class CalendarWidget extends StatelessWidget {
  final DateTime selectedDay;
  final DateTime focusedDay;
  final Function(DateTime, DateTime) onDaySelected;
  final List<Task> allTasks;

  const CalendarWidget({
    super.key,
    required this.selectedDay,
    required this.focusedDay,
    required this.onDaySelected,
    required this.allTasks,
  });

  // Zwraca listę zadań dla danego dnia
  List<Task> _getTasksForDay(DateTime day) {
    return allTasks.where((task) {
      return task.date.year == day.year &&
          task.date.month == day.month &&
          task.date.day == day.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: TableCalendar<Task>(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: focusedDay,
        selectedDayPredicate: (day) => isSameDay(selectedDay, day),
        onDaySelected: onDaySelected,
        calendarFormat: CalendarFormat.month,
        startingDayOfWeek: StartingDayOfWeek.monday,
        eventLoader: _getTasksForDay, // ładowanie zadań dla każdego dnia
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: const TextStyle(
            color: AppColors.secondary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          leftChevronIcon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.chevron_left,
                color: AppColors.primary, size: 22),
          ),
          rightChevronIcon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.chevron_right,
                color: AppColors.primary, size: 22),
          ),
        ),
        daysOfWeekStyle: const DaysOfWeekStyle(
          weekdayStyle: TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
          ),
          weekendStyle: TextStyle(
            color: AppColors.brown,
            fontWeight: FontWeight.w600,
          ),
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: const TextStyle(color: AppColors.brown),
          defaultTextStyle: const TextStyle(color: AppColors.dark),
          selectedDecoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
          ),
          selectedTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          todayDecoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.accent, width: 2),
          ),
          todayTextStyle: const TextStyle(
            color: AppColors.accent,
            fontWeight: FontWeight.bold,
          ),
          // Ukrywamy domyślne markery - użyjemy własnych
          markersMaxCount: 0,
        ),
        // Własny builder dla dni z zadaniami
        calendarBuilders: CalendarBuilders<Task>(
          markerBuilder: (context, day, events) {
            if (events.isEmpty) return const SizedBox.shrink();

            // Sprawdzamy ile zadań jest wykonanych
            final completedCount = events.where((t) => t.isDone).length;
            final allCompleted = completedCount == events.length;
            final hasIncomplete = completedCount < events.length;

            // Wybór koloru kropki
            Color dotColor;
            if (allCompleted) {
              dotColor = AppColors.brown; // wszystkie wykonane
            } else if (hasIncomplete) {
              dotColor = AppColors.accent; // są niewykonane
            } else {
              dotColor = AppColors.primary;
            }

            return Positioned(
              bottom: 4,
              child: Container(
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: dotColor.withOpacity(0.5),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                width: 6,
                height: 6,
              ),
            );
          },
          // Niestandardowy builder dla zwykłych dni z zadaniami
          defaultBuilder: (context, day, focusedDay) {
            final tasks = _getTasksForDay(day);
            if (tasks.isEmpty) return null;

            return Container(
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${day.day}',
                style: const TextStyle(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}