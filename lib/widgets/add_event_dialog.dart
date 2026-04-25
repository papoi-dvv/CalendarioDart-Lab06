import 'package:flutter/material.dart';
import '../models/event.dart';
import '../models/theme.dart';
import '../services/event_service.dart';
import '../services/notification_service.dart';

class AddEventDialog extends StatefulWidget {
  final DateTime selectedDate;
  final Event? existingEvent;
  final VoidCallback onEventAdded;

  const AddEventDialog({
    required this.selectedDate,
    this.existingEvent,
    required this.onEventAdded,
    super.key,
  });

  @override
  State<AddEventDialog> createState() => _AddEventDialogState();
}

class _AddEventDialogState extends State<AddEventDialog> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TimeOfDay selectedTime;
  late Duration selectedDuration;
  late EventCategory selectedCategory;
  late bool hasReminder;
  late int reminderMinutesBefore;

  @override
  void initState() {
    super.initState();
    if (widget.existingEvent != null) {
      titleController = TextEditingController(text: widget.existingEvent!.title);
      descriptionController =
          TextEditingController(text: widget.existingEvent!.description);
      selectedTime = TimeOfDay.fromDateTime(widget.existingEvent!.dateTime);
      selectedDuration = widget.existingEvent!.duration;
      selectedCategory = widget.existingEvent!.category;
      hasReminder = widget.existingEvent!.hasReminder;
      reminderMinutesBefore = widget.existingEvent!.reminderMinutesBefore;
    } else {
      titleController = TextEditingController();
      descriptionController = TextEditingController();
      selectedTime = TimeOfDay.now();
      selectedDuration = const Duration(minutes: 60);
      selectedCategory = EventCategory.personal;
      hasReminder = false;
      reminderMinutesBefore = 15;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  void _saveEvent() async {
    if (titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un título'),
          backgroundColor: AppTheme.neonPink,
        ),
      );
      return;
    }

    final dateTime = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    final event = Event(
      id: widget.existingEvent?.id,
      title: titleController.text,
      description: descriptionController.text,
      dateTime: dateTime,
      duration: selectedDuration,
      category: selectedCategory,
      hasReminder: hasReminder,
      reminderMinutesBefore: reminderMinutesBefore,
    );

    final eventService = EventService();
    if (widget.existingEvent != null) {
      await eventService.updateEvent(event);
    } else {
      await eventService.addEvent(event);
    }

    // Schedule notification if reminder is enabled
    if (hasReminder) {
      final reminderDateTime = dateTime.subtract(Duration(minutes: reminderMinutesBefore));
      final notificationService = NotificationService();
      await notificationService.scheduleNotification(
        id: event.id.hashCode,
        title: 'Recordatorio: ${event.title}',
        body: event.description,
        scheduledDate: reminderDateTime,
      );
    }

    widget.onEventAdded();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      backgroundColor: AppTheme.darkBg2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(
          color: AppTheme.neonCyan,
          width: 2,
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.neonGreen, AppTheme.neonCyan],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.existingEvent != null ? 'Editar Evento' : 'Nuevo Evento',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkBg,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Título',
                style: TextStyle(
                  color: AppTheme.neonGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Título del evento',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  filled: true,
                  fillColor: AppTheme.darkBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.neonGreen,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.neonGreen,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.neonCyan,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Descripción',
                style: TextStyle(
                  color: AppTheme.neonGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Descripción',
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  filled: true,
                  fillColor: AppTheme.darkBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.neonGreen,
                      width: 2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.neonGreen,
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppTheme.neonCyan,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Hora',
                style: TextStyle(
                  color: AppTheme.neonGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.neonPurple, AppTheme.neonPink],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        selectedTime.format(context),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.neonGreen,
                      foregroundColor: AppTheme.darkBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _selectTime,
                    child: const Text('Cambiar'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Duración',
                style: TextStyle(
                  color: AppTheme.neonGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.neonCyan,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: AppTheme.darkBg,
                ),
                child: DropdownButton<Duration>(
                  value: selectedDuration,
                  isExpanded: true,
                  dropdownColor: AppTheme.darkBg2,
                  underline: const SizedBox(),
                  style: const TextStyle(color: AppTheme.neonGreen),
                  items: [
                    const Duration(minutes: 30),
                    const Duration(minutes: 60),
                    const Duration(hours: 2),
                    const Duration(hours: 3),
                  ].map((duration) {
                    return DropdownMenuItem(
                      value: duration,
                      child: Text('${duration.inMinutes} minutos'),
                    );
                  }).toList(),
                  onChanged: (Duration? value) {
                    setState(() {
                      selectedDuration = value!;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Categoría',
                style: TextStyle(
                  color: AppTheme.neonGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.neonCyan,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: AppTheme.darkBg,
                ),
                child: DropdownButton<EventCategory>(
                  value: selectedCategory,
                  isExpanded: true,
                  dropdownColor: AppTheme.darkBg2,
                  underline: const SizedBox(),
                  style: const TextStyle(color: AppTheme.neonGreen),
                  items: EventCategory.values.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.toString().split('.').last),
                    );
                  }).toList(),
                  onChanged: (EventCategory? value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.darkBg,
                  border: Border.all(
                    color: AppTheme.neonYellow,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: CheckboxListTile(
                  title: const Text(
                    'Agregar recordatorio',
                    style: TextStyle(color: AppTheme.neonYellow),
                  ),
                  value: hasReminder,
                  checkColor: AppTheme.darkBg,
                  activeColor: AppTheme.neonYellow,
                  onChanged: (bool? value) {
                    setState(() {
                      hasReminder = value ?? false;
                    });
                  },
                ),
              ),
              if (hasReminder) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppTheme.neonCyan,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    color: AppTheme.darkBg,
                  ),
                  child: DropdownButton<int>(
                    value: reminderMinutesBefore,
                    isExpanded: true,
                    dropdownColor: AppTheme.darkBg2,
                    underline: const SizedBox(),
                    style: const TextStyle(color: AppTheme.neonCyan),
                    items: [5, 10, 15, 30, 60]
                        .map((minutes) {
                          return DropdownMenuItem(
                            value: minutes,
                            child: Text('$minutes minutos antes'),
                          );
                        })
                        .toList(),
                    onChanged: (int? value) {
                      setState(() {
                        reminderMinutesBefore = value!;
                      });
                    },
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: AppTheme.neonPink),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.neonGreen,
                      foregroundColor: AppTheme.darkBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saveEvent,
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddEventDialogState extends State<AddEventDialog> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TimeOfDay selectedTime;
  late Duration selectedDuration;
  late EventCategory selectedCategory;
  late bool hasReminder;
  late int reminderMinutesBefore;

  @override
  void initState() {
    super.initState();
    if (widget.existingEvent != null) {
      titleController = TextEditingController(text: widget.existingEvent!.title);
      descriptionController =
          TextEditingController(text: widget.existingEvent!.description);
      selectedTime = TimeOfDay.fromDateTime(widget.existingEvent!.dateTime);
      selectedDuration = widget.existingEvent!.duration;
      selectedCategory = widget.existingEvent!.category;
      hasReminder = widget.existingEvent!.hasReminder;
      reminderMinutesBefore = widget.existingEvent!.reminderMinutesBefore;
    } else {
      titleController = TextEditingController();
      descriptionController = TextEditingController();
      selectedTime = TimeOfDay.now();
      selectedDuration = const Duration(minutes: 60);
      selectedCategory = EventCategory.personal;
      hasReminder = false;
      reminderMinutesBefore = 15;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );
    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  void _saveEvent() async {
    if (titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingresa un título')),
      );
      return;
    }

    final dateTime = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    final event = Event(
      id: widget.existingEvent?.id,
      title: titleController.text,
      description: descriptionController.text,
      dateTime: dateTime,
      duration: selectedDuration,
      category: selectedCategory,
      hasReminder: hasReminder,
      reminderMinutesBefore: reminderMinutesBefore,
    );

    final eventService = EventService();
    if (widget.existingEvent != null) {
      await eventService.updateEvent(event);
    } else {
      await eventService.addEvent(event);
    }

    // Schedule notification if reminder is enabled
    if (hasReminder) {
      final reminderDateTime = dateTime.subtract(Duration(minutes: reminderMinutesBefore));
      final notificationService = NotificationService();
      await notificationService.scheduleNotification(
        id: event.id.hashCode,
        title: 'Recordatorio: ${event.title}',
        body: event.description,
        scheduledDate: reminderDateTime,
      );
    }

    widget.onEventAdded();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existingEvent != null ? 'Editar Evento' : 'Nuevo Evento',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  hintText: 'Título del evento',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Descripción',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Chip(
                      label: Text(selectedTime.format(context)),
                      onDeleted: null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _selectTime,
                    child: const Text('Hora'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButton<Duration>(
                value: selectedDuration,
                isExpanded: true,
                items: [
                  const Duration(minutes: 30),
                  const Duration(minutes: 60),
                  const Duration(hours: 2),
                  const Duration(hours: 3),
                ].map((duration) {
                  return DropdownMenuItem(
                    value: duration,
                    child: Text('${duration.inMinutes} minutos'),
                  );
                }).toList(),
                onChanged: (Duration? value) {
                  setState(() {
                    selectedDuration = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButton<EventCategory>(
                value: selectedCategory,
                isExpanded: true,
                items: EventCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category.toString().split('.').last),
                  );
                }).toList(),
                onChanged: (EventCategory? value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Agregar recordatorio'),
                value: hasReminder,
                onChanged: (bool? value) {
                  setState(() {
                    hasReminder = value ?? false;
                  });
                },
              ),
              if (hasReminder) ...[
                const SizedBox(height: 8),
                DropdownButton<int>(
                  value: reminderMinutesBefore,
                  isExpanded: true,
                  items: [5, 10, 15, 30, 60]
                      .map((minutes) {
                        return DropdownMenuItem(
                          value: minutes,
                          child: Text('$minutes minutos antes'),
                        );
                      })
                      .toList(),
                  onChanged: (int? value) {
                    setState(() {
                      reminderMinutesBefore = value!;
                    });
                  },
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveEvent,
                    child: const Text('Guardar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
