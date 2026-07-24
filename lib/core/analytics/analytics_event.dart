enum AnalyticsEvent {
  tutorialStarted('tutorial_started'),
  tutorialLessonStarted('tutorial_lesson_started'),
  tutorialLessonCompleted('tutorial_lesson_completed'),
  tutorialCompleted('tutorial_completed'),
  cpuBeginnerStarted('cpu_beginner_started'),
  cpuBeginnerCompleted('cpu_beginner_completed'),
  cpuIntermediateStarted('cpu_intermediate_started'),
  cpuIntermediateCompleted('cpu_intermediate_completed'),
  retreatUsed('retreat_used'),
  ambushUsed('ambush_used'),
  battleStarted('battle_started'),
  battleResult('battle_result');

  const AnalyticsEvent(this.name);

  final String name;
}
