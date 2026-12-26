const DEFAULT_USER_ID = 'maya-patel-demo';

const DEFAULT_THERAPIST = {
  id: 'priya-mehta-pt',
  name: 'Priya Mehta, PT',
  firstName: 'Priya',
  title: 'Orthopedic physiotherapist',
  clinic: 'Kinetic Sports & Recovery',
  bio: 'Specialist in knee mobility, post-surgical rehab, and return-to-sport strength.',
  avatarAsset: 'assets/images/therapist_priya.jpg',
  availableDates: [
    { dayLabel: 'Mon', dateNumber: 14, isoDate: '2026-09-14', fullLabel: 'Monday, 14 September' },
    { dayLabel: 'Tue', dateNumber: 15, isoDate: '2026-09-15', fullLabel: 'Tuesday, 15 September' },
    { dayLabel: 'Wed', dateNumber: 16, isoDate: '2026-09-16', fullLabel: 'Wednesday, 16 September' },
    { dayLabel: 'Thu', dateNumber: 17, isoDate: '2026-09-17', fullLabel: 'Thursday, 17 September' },
    { dayLabel: 'Fri', dateNumber: 18, isoDate: '2026-09-18', fullLabel: 'Friday, 18 September' },
  ],
  availableTimes: ['9:00 AM', '10:30 AM', '2:00 PM'],
};

const DEFAULT_PLAN = {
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
    {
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
    },
    {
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
    },
    {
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
    },
  ],
};

const DEFAULT_CHECK_INS = [
  {
    id: 'ci-2026-09-14',
    dateLabel: 'Mon, 14 Sep',
    shortDateLabel: '14 Sep',
    isoDate: '2026-09-14',
    discomfort: 4,
    movement: 'About the same',
    note: 'A little stiff after my walk.',
    createdAt: '2026-09-14T10:15:00.000Z',
  },
  {
    id: 'ci-2026-09-12',
    dateLabel: 'Sat, 12 Sep',
    shortDateLabel: '12 Sep',
    isoDate: '2026-09-12',
    discomfort: 5,
    movement: 'About the same',
    note: 'Movement felt about the same.',
    createdAt: '2026-09-12T18:20:00.000Z',
  },
  {
    id: 'ci-2026-09-10',
    dateLabel: 'Thu, 10 Sep',
    shortDateLabel: '10 Sep',
    isoDate: '2026-09-10',
    discomfort: 5,
    movement: 'Easier',
    note: 'Felt better after the session.',
    createdAt: '2026-09-10T17:45:00.000Z',
  },
  {
    id: 'ci-2026-09-08',
    dateLabel: 'Tue, 8 Sep',
    shortDateLabel: '8 Sep',
    isoDate: '2026-09-08',
    discomfort: 7,
    movement: 'Harder',
    note: 'More discomfort on the stairs.',
    createdAt: '2026-09-08T19:00:00.000Z',
  },
];

const DEFAULT_VISITS = [
  {
    id: 'visit-2026-09-18',
    type: 'Video follow-up',
    therapistId: DEFAULT_THERAPIST.id,
    therapistName: DEFAULT_THERAPIST.name,
    dateLabel: 'Fri, 18 Sep',
    fullDateLabel: 'Friday, 18 September',
    isoDate: '2026-09-18',
    timeLabel: '10:30 AM',
    durationMinutes: 25,
    status: 'upcoming',
    videoLink: 'https://meet.kineticphysio.app/room/maya-priya-sep18',
    createdAt: '2026-09-11T09:00:00.000Z',
  },
];

const DEFAULT_MESSAGES = [
  {
    id: 'msg-1',
    senderRole: 'therapist',
    senderName: 'Priya Mehta, PT',
    text: 'Hi Maya, how did the knee mobility session feel today?',
    timeLabel: '10:38 AM',
    dateGroup: 'MONDAY, 14 SEPTEMBER',
    createdAt: '2026-09-14T10:38:00.000Z',
  },
  {
    id: 'msg-2',
    senderRole: 'patient',
    senderName: 'Maya Patel',
    text: 'The heel slides felt good. My knee was a little stiff after walking.',
    timeLabel: '10:40 AM',
    dateGroup: 'MONDAY, 14 SEPTEMBER',
    createdAt: '2026-09-14T10:40:00.000Z',
  },
  {
    id: 'msg-3',
    senderRole: 'therapist',
    senderName: 'Priya Mehta, PT',
    text: 'Thanks for letting me know. Let’s review that at our next visit.',
    timeLabel: '10:42 AM',
    dateGroup: 'MONDAY, 14 SEPTEMBER',
    createdAt: '2026-09-14T10:42:00.000Z',
  },
];

const DEFAULT_REMINDERS = {
  exerciseSessions: true,
  exerciseSchedule: 'Mon, Wed, Fri · 6:00 PM',
  dailyCheckIn: false,
  dailyCheckInSchedule: 'Every day · 7:30 PM',
  appointments: true,
  appointmentsSchedule: '1 hour before a visit',
  quietHours: 'No reminders from 9:00 PM to 8:00 AM.',
};

const DEFAULT_USER_PROFILE = {
  id: DEFAULT_USER_ID,
  fullName: 'Maya Patel',
  firstName: 'Maya',
  age: 29,
  email: 'maya@example.com',
  phone: '+91 98765 43210',
  emergencyContact: 'Rohan Patel · +91 98765 11223',
  authProvider: 'password',
  goal: 'Move with less pain',
  bodyArea: 'Right knee',
  startingDiscomfort: 4,
  onboardingCompleted: true,
  twoFactorEnabled: false,
  createdAt: '2026-09-01T08:00:00.000Z',
};

function buildSeedState() {
  return {
    users: {
      [DEFAULT_USER_ID]: {
        profile: { ...DEFAULT_USER_PROFILE },
        passwordHash: null,
        plan: JSON.parse(JSON.stringify(DEFAULT_PLAN)),
        checkIns: JSON.parse(JSON.stringify(DEFAULT_CHECK_INS)),
        visits: JSON.parse(JSON.stringify(DEFAULT_VISITS)),
        messages: JSON.parse(JSON.stringify(DEFAULT_MESSAGES)),
        reminders: { ...DEFAULT_REMINDERS },
      },
    },
    therapists: {
      [DEFAULT_THERAPIST.id]: JSON.parse(JSON.stringify(DEFAULT_THERAPIST)),
    },
  };
}

module.exports = {
  DEFAULT_USER_ID,
  DEFAULT_THERAPIST,
  DEFAULT_PLAN,
  DEFAULT_CHECK_INS,
  DEFAULT_VISITS,
  DEFAULT_MESSAGES,
  DEFAULT_REMINDERS,
  DEFAULT_USER_PROFILE,
  buildSeedState,
};
