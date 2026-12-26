import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.firstName,
    required this.email,
    this.age,
    this.phone = '',
    this.emergencyContact = '',
    this.authProvider = 'password',
    this.twoFactorEnabled = false,
    required this.goal,
    required this.bodyArea,
    required this.startingDiscomfort,
    required this.onboardingCompleted,
  });

  final String id;
  final String fullName;
  final String firstName;
  final int? age;
  final String email;
  final String phone;
  final String emergencyContact;
  final String authProvider;
  final bool twoFactorEnabled;
  final String goal;
  final String bodyArea;
  final int startingDiscomfort;
  final bool onboardingCompleted;

  UserProfile copyWith({
    String? fullName,
    String? firstName,
    int? age,
    String? email,
    String? phone,
    String? emergencyContact,
    String? authProvider,
    bool? twoFactorEnabled,
    String? goal,
    String? bodyArea,
    int? startingDiscomfort,
    bool? onboardingCompleted,
  }) {
    final resolvedFull = fullName ?? this.fullName;
    final resolvedFirst =
        firstName ?? (resolvedFull.trim().split(RegExp(r'\s+')).first);
    return UserProfile(
      id: id,
      fullName: resolvedFull,
      firstName: resolvedFirst,
      age: age ?? this.age,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      authProvider: authProvider ?? this.authProvider,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      goal: goal ?? this.goal,
      bodyArea: bodyArea ?? this.bodyArea,
      startingDiscomfort: startingDiscomfort ?? this.startingDiscomfort,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final full = (json['fullName'] as String?) ?? 'Maya Patel';
    return UserProfile(
      id: (json['id'] as String?) ?? 'maya-patel-demo',
      fullName: full,
      firstName: (json['firstName'] as String?) ?? full.split(' ').first,
      age: (json['age'] as num?)?.toInt(),
      email: (json['email'] as String?) ?? 'maya@example.com',
      phone: (json['phone'] as String?) ?? '',
      emergencyContact: (json['emergencyContact'] as String?) ?? '',
      authProvider: (json['authProvider'] as String?) ?? 'password',
      twoFactorEnabled: (json['twoFactorEnabled'] as bool?) ?? false,
      goal: (json['goal'] as String?) ?? 'Move with less pain',
      bodyArea: (json['bodyArea'] as String?) ?? 'Right knee',
      startingDiscomfort: (json['startingDiscomfort'] as num?)?.toInt() ?? 4,
      onboardingCompleted: (json['onboardingCompleted'] as bool?) ?? true,
    );
  }

  static const demo = UserProfile(
    id: 'maya-patel-demo',
    fullName: 'Maya Patel',
    firstName: 'Maya',
    age: 29,
    email: 'maya@example.com',
    phone: '+91 98765 43210',
    emergencyContact: 'Rohan Patel · +91 98765 11223',
    authProvider: 'password',
    twoFactorEnabled: false,
    goal: 'Move with less pain',
    bodyArea: 'Right knee',
    startingDiscomfort: 4,
    onboardingCompleted: true,
  );
}

@immutable
class ExerciseItem {
  const ExerciseItem({
    required this.id,
    required this.order,
    required this.title,
    required this.bodyArea,
    required this.category,
    required this.sets,
    required this.repsPerSet,
    required this.restSeconds,
    required this.imageAsset,
    required this.steps,
    required this.safetyTitle,
    required this.safetyBody,
    required this.completed,
  });

  final String id;
  final int order;
  final String title;
  final String bodyArea;
  final String category;
  final int sets;
  final int repsPerSet;
  final int restSeconds;
  final String imageAsset;
  final List<String> steps;
  final String safetyTitle;
  final String safetyBody;
  final bool completed;

  String get subtitle => '$sets sets × $repsPerSet reps';

  ExerciseItem copyWith({bool? completed}) => ExerciseItem(
        id: id,
        order: order,
        title: title,
        bodyArea: bodyArea,
        category: category,
        sets: sets,
        repsPerSet: repsPerSet,
        restSeconds: restSeconds,
        imageAsset: imageAsset,
        steps: steps,
        safetyTitle: safetyTitle,
        safetyBody: safetyBody,
        completed: completed ?? this.completed,
      );

  factory ExerciseItem.fromJson(Map<String, dynamic> json) {
    return ExerciseItem(
      id: json['id'] as String,
      order: (json['order'] as num?)?.toInt() ?? 1,
      title: json['title'] as String,
      bodyArea: (json['bodyArea'] as String?) ?? 'Right knee',
      category: (json['category'] as String?) ?? 'Mobility',
      sets: (json['sets'] as num?)?.toInt() ?? 2,
      repsPerSet: (json['repsPerSet'] as num?)?.toInt() ?? 8,
      restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 30,
      imageAsset: ((json['imageAsset'] as String?) ??
              'assets/images/exercise_heel_slides.jpg')
          .replaceAll('.png', '.jpg'),
      steps: (json['steps'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      safetyTitle:
          (json['safetyTitle'] as String?) ?? 'If you feel sharp pain, stop',
      safetyBody: (json['safetyBody'] as String?) ??
          'Check with your physiotherapist before continuing.',
      completed: (json['completed'] as bool?) ?? false,
    );
  }
}

@immutable
class RecoveryPlan {
  const RecoveryPlan({
    required this.id,
    required this.title,
    required this.sessionTitle,
    required this.focusLabel,
    required this.weekLabel,
    required this.weekSpanLabel,
    required this.durationMinutes,
    required this.totalSessionsThisWeek,
    required this.completedSessionsThisWeek,
    required this.therapistNoteAuthor,
    required this.therapistNote,
    required this.exercises,
  });

  final String id;
  final String title;
  final String sessionTitle;
  final String focusLabel;
  final String weekLabel;
  final String weekSpanLabel;
  final int durationMinutes;
  final int totalSessionsThisWeek;
  final int completedSessionsThisWeek;
  final String therapistNoteAuthor;
  final String therapistNote;
  final List<ExerciseItem> exercises;

  RecoveryPlan copyWith({
    int? completedSessionsThisWeek,
    List<ExerciseItem>? exercises,
  }) =>
      RecoveryPlan(
        id: id,
        title: title,
        sessionTitle: sessionTitle,
        focusLabel: focusLabel,
        weekLabel: weekLabel,
        weekSpanLabel: weekSpanLabel,
        durationMinutes: durationMinutes,
        totalSessionsThisWeek: totalSessionsThisWeek,
        completedSessionsThisWeek:
            completedSessionsThisWeek ?? this.completedSessionsThisWeek,
        therapistNoteAuthor: therapistNoteAuthor,
        therapistNote: therapistNote,
        exercises: exercises ?? this.exercises,
      );

  factory RecoveryPlan.fromJson(Map<String, dynamic> json) {
    return RecoveryPlan(
      id: (json['id'] as String?) ?? 'right-knee-recovery',
      title: (json['title'] as String?) ?? 'Right knee recovery',
      sessionTitle: (json['sessionTitle'] as String?) ?? 'Knee mobility',
      focusLabel: (json['focusLabel'] as String?) ?? 'Focus: comfortable movement',
      weekLabel: (json['weekLabel'] as String?) ?? 'WEEK 2 / DAY 1',
      weekSpanLabel: (json['weekSpanLabel'] as String?) ?? 'WEEK 2 OF 6',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 12,
      totalSessionsThisWeek:
          (json['totalSessionsThisWeek'] as num?)?.toInt() ?? 3,
      completedSessionsThisWeek:
          (json['completedSessionsThisWeek'] as num?)?.toInt() ?? 2,
      therapistNoteAuthor: (json['therapistNoteAuthor'] as String?) ?? 'Priya',
      therapistNote: (json['therapistNote'] as String?) ??
          'Move at a pace that feels comfortable.',
      exercises: (json['exercises'] as List<dynamic>?)
              ?.map((e) => ExerciseItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          demo.exercises,
    );
  }

  static const demo = RecoveryPlan(
    id: 'right-knee-recovery',
    title: 'Right knee recovery',
    sessionTitle: 'Knee mobility',
    focusLabel: 'Focus: comfortable movement',
    weekLabel: 'WEEK 2 / DAY 1',
    weekSpanLabel: 'WEEK 2 OF 6',
    durationMinutes: 12,
    totalSessionsThisWeek: 3,
    completedSessionsThisWeek: 2,
    therapistNoteAuthor: 'Priya',
    therapistNote: 'Move at a pace that feels comfortable.',
    exercises: [
      ExerciseItem(
        id: 'heel-slides',
        order: 1,
        title: 'Heel slides',
        bodyArea: 'Right knee',
        category: 'Mobility',
        sets: 2,
        repsPerSet: 8,
        restSeconds: 30,
        imageAsset: 'assets/images/exercise_heel_slides.jpg',
        steps: [
          'Lie on your back with your legs extended.',
          'Gently slide your heel toward you, then back out.',
        ],
        safetyTitle: 'If you feel sharp pain, stop',
        safetyBody: 'Check with your physiotherapist before continuing.',
        completed: true,
      ),
      ExerciseItem(
        id: 'seated-knee-extension',
        order: 2,
        title: 'Seated knee extension',
        bodyArea: 'Right knee',
        category: 'Strength',
        sets: 2,
        repsPerSet: 8,
        restSeconds: 30,
        imageAsset: 'assets/images/exercise_heel_slides.jpg',
        steps: [
          'Sit tall in a sturdy chair with both feet flat on the floor.',
          'Slowly straighten your right knee, pause for 2 seconds, then lower with control.',
        ],
        safetyTitle: 'Keep the movement smooth',
        safetyBody: 'Avoid locking your knee quickly at the top.',
        completed: false,
      ),
      ExerciseItem(
        id: 'supported-sit-to-stand',
        order: 3,
        title: 'Supported sit-to-stand',
        bodyArea: 'Right knee',
        category: 'Control',
        sets: 2,
        repsPerSet: 6,
        restSeconds: 45,
        imageAsset: 'assets/images/exercise_heel_slides.jpg',
        steps: [
          'Start seated with your feet hip-width apart and slightly under your knees.',
          'Lean gently forward and push evenly through both heels to stand tall.',
        ],
        safetyTitle: 'Use hand support if needed',
        safetyBody: 'Rest between sets and stop if discomfort rises sharply.',
        completed: false,
      ),
    ],
  );
}

@immutable
class CheckInEntry {
  const CheckInEntry({
    required this.id,
    required this.dateLabel,
    required this.shortDateLabel,
    required this.discomfort,
    required this.movement,
    required this.note,
  });

  final String id;
  final String dateLabel;
  final String shortDateLabel;
  final int discomfort;
  final String movement;
  final String note;

  factory CheckInEntry.fromJson(Map<String, dynamic> json) {
    return CheckInEntry(
      id: (json['id'] as String?) ?? DateTime.now().toIso8601String(),
      dateLabel: (json['dateLabel'] as String?) ?? 'Mon, 14 Sep',
      shortDateLabel: (json['shortDateLabel'] as String?) ?? '14 Sep',
      discomfort: (json['discomfort'] as num?)?.toInt() ?? 4,
      movement: (json['movement'] as String?) ?? 'About the same',
      note: (json['note'] as String?) ?? '',
    );
  }

  static const demoList = [
    CheckInEntry(
      id: 'ci-1',
      dateLabel: 'Mon, 14 Sep',
      shortDateLabel: '14 Sep',
      discomfort: 4,
      movement: 'About the same',
      note: 'A little stiff after my walk.',
    ),
    CheckInEntry(
      id: 'ci-2',
      dateLabel: 'Sat, 12 Sep',
      shortDateLabel: '12 Sep',
      discomfort: 5,
      movement: 'About the same',
      note: 'Movement felt about the same.',
    ),
    CheckInEntry(
      id: 'ci-3',
      dateLabel: 'Thu, 10 Sep',
      shortDateLabel: '10 Sep',
      discomfort: 5,
      movement: 'Easier',
      note: 'Felt better after the session.',
    ),
    CheckInEntry(
      id: 'ci-4',
      dateLabel: 'Tue, 8 Sep',
      shortDateLabel: '8 Sep',
      discomfort: 7,
      movement: 'Harder',
      note: 'More discomfort on the stairs.',
    ),
  ];
}

@immutable
class VisitAppointment {
  const VisitAppointment({
    required this.id,
    required this.type,
    required this.therapistName,
    required this.dateLabel,
    required this.fullDateLabel,
    required this.timeLabel,
    required this.durationMinutes,
    required this.status,
  });

  final String id;
  final String type;
  final String therapistName;
  final String dateLabel;
  final String fullDateLabel;
  final String timeLabel;
  final int durationMinutes;
  final String status;

  bool get isUpcoming => status == 'upcoming';

  factory VisitAppointment.fromJson(Map<String, dynamic> json) {
    return VisitAppointment(
      id: (json['id'] as String?) ?? 'visit-1',
      type: (json['type'] as String?) ?? 'Video follow-up',
      therapistName: (json['therapistName'] as String?) ?? 'Priya Mehta, PT',
      dateLabel: (json['dateLabel'] as String?) ?? 'Fri, 18 Sep',
      fullDateLabel: (json['fullDateLabel'] as String?) ?? 'Friday, 18 September',
      timeLabel: (json['timeLabel'] as String?) ?? '10:30 AM',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 25,
      status: (json['status'] as String?) ?? 'upcoming',
    );
  }

  static const demo = VisitAppointment(
    id: 'visit-2026-09-18',
    type: 'Video follow-up',
    therapistName: 'Priya Mehta, PT',
    dateLabel: 'Fri, 18 Sep',
    fullDateLabel: 'Friday, 18 September',
    timeLabel: '10:30 AM',
    durationMinutes: 25,
    status: 'upcoming',
  );
}

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderRole,
    required this.text,
    required this.timeLabel,
    required this.dateGroup,
  });

  final String id;
  final String senderRole;
  final String text;
  final String timeLabel;
  final String dateGroup;

  bool get isPatient => senderRole == 'patient';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: (json['id'] as String?) ?? DateTime.now().toIso8601String(),
      senderRole: (json['senderRole'] as String?) ?? 'patient',
      text: (json['text'] as String?) ?? '',
      timeLabel: (json['timeLabel'] as String?) ?? 'Now',
      dateGroup: (json['dateGroup'] as String?) ?? 'MONDAY, 14 SEPTEMBER',
    );
  }

  static const demoList = [
    ChatMessage(
      id: 'msg-1',
      senderRole: 'therapist',
      text: 'Hi Maya, how did the knee mobility session feel today?',
      timeLabel: '10:38 AM',
      dateGroup: 'MONDAY, 14 SEPTEMBER',
    ),
    ChatMessage(
      id: 'msg-2',
      senderRole: 'patient',
      text:
          'The heel slides felt good. My knee was a little stiff after walking.',
      timeLabel: '10:40 AM',
      dateGroup: 'MONDAY, 14 SEPTEMBER',
    ),
    ChatMessage(
      id: 'msg-3',
      senderRole: 'therapist',
      text: 'Thanks for letting me know. Let’s review that at our next visit.',
      timeLabel: '10:42 AM',
      dateGroup: 'MONDAY, 14 SEPTEMBER',
    ),
  ];
}

@immutable
class ReminderSettings {
  const ReminderSettings({
    required this.exerciseSessions,
    required this.exerciseSchedule,
    required this.dailyCheckIn,
    required this.dailyCheckInSchedule,
    required this.appointments,
    required this.appointmentsSchedule,
    required this.quietHours,
  });

  final bool exerciseSessions;
  final String exerciseSchedule;
  final bool dailyCheckIn;
  final String dailyCheckInSchedule;
  final bool appointments;
  final String appointmentsSchedule;
  final String quietHours;

  ReminderSettings copyWith({
    bool? exerciseSessions,
    bool? dailyCheckIn,
    bool? appointments,
  }) =>
      ReminderSettings(
        exerciseSessions: exerciseSessions ?? this.exerciseSessions,
        exerciseSchedule: exerciseSchedule,
        dailyCheckIn: dailyCheckIn ?? this.dailyCheckIn,
        dailyCheckInSchedule: dailyCheckInSchedule,
        appointments: appointments ?? this.appointments,
        appointmentsSchedule: appointmentsSchedule,
        quietHours: quietHours,
      );

  Map<String, dynamic> toJson() => {
        'exerciseSessions': exerciseSessions,
        'exerciseSchedule': exerciseSchedule,
        'dailyCheckIn': dailyCheckIn,
        'dailyCheckInSchedule': dailyCheckInSchedule,
        'appointments': appointments,
        'appointmentsSchedule': appointmentsSchedule,
        'quietHours': quietHours,
      };

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    return ReminderSettings(
      exerciseSessions: (json['exerciseSessions'] as bool?) ?? true,
      exerciseSchedule:
          (json['exerciseSchedule'] as String?) ?? 'Mon, Wed, Fri · 6:00 PM',
      dailyCheckIn: (json['dailyCheckIn'] as bool?) ?? false,
      dailyCheckInSchedule:
          (json['dailyCheckInSchedule'] as String?) ?? 'Every day · 7:30 PM',
      appointments: (json['appointments'] as bool?) ?? true,
      appointmentsSchedule:
          (json['appointmentsSchedule'] as String?) ?? '1 hour before a visit',
      quietHours: (json['quietHours'] as String?) ??
          'No reminders from 9:00 PM to 8:00 AM.',
    );
  }

  static const demo = ReminderSettings(
    exerciseSessions: true,
    exerciseSchedule: 'Mon, Wed, Fri · 6:00 PM',
    dailyCheckIn: false,
    dailyCheckInSchedule: 'Every day · 7:30 PM',
    appointments: true,
    appointmentsSchedule: '1 hour before a visit',
    quietHours: 'No reminders from 9:00 PM to 8:00 AM.',
  );
}
