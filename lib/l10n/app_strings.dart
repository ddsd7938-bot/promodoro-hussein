class AppStrings {
  final bool isAr;
  const AppStrings(this.isAr);

  String tr(String ar, String en) => isAr ? ar : en;

  String get appName => tr('برومودورو', 'Promodoro');
  String get ownerSubtitle => tr('تطوير: حسين علي', 'By Hussein Ali');
  String get navTimer => tr('المؤقت', 'Timer');
  String get navTasks => tr('المهام', 'Tasks');
  String get navSounds => tr('الأصوات', 'Sounds');
  String get navStats => tr('الإحصائيات', 'Stats');
  String get navStudio => tr('التخصيص', 'Studio');

  String get focusPhase => tr('وقت التركيز', 'Focus Time');
  String get shortBreakPhase => tr('استراحة قصيرة', 'Short Break');
  String get longBreakPhase => tr('استراحة طويلة', 'Long Break');
  String get flowtimePhase => tr('تدفق حر', 'Flowtime');

  String get start => tr('ابدأ التركيز', 'Start Focus');
  String get resume => tr('استئناف', 'Resume');
  String get pause => tr('إيقاف مؤقت', 'Pause');
  String get reset => tr('إعادة ضبط', 'Reset');
  String get skip => tr('تخطي', 'Skip');
  String get finishAndBreak => tr('إنهاء وأخذ استراحة', 'Finish & Take Break');
}
