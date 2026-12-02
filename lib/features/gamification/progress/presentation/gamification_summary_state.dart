import '../domain/gamification_progress.dart';

enum GamificationSummaryStatus { loading, ready, failed, sessionExpired }

class GamificationSummaryState {
  const GamificationSummaryState({
    this.status = GamificationSummaryStatus.loading,
    this.progress,
  });

  final GamificationSummaryStatus status;
  final GamificationProgress? progress;
}
