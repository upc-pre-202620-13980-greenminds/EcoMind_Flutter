import 'package:ecomind_parents/core/service_locator.dart';
import 'package:ecomind_parents/features/users/domain/achievement.dart';
import 'package:ecomind_parents/features/users/domain/users_exception.dart';
import 'package:ecomind_parents/features/users/presentation/achievement_share/achievement_share_page.dart';
import 'package:ecomind_parents/features/users/presentation/achievement_share/achievement_share_view_model.dart';
import 'package:flutter/material.dart';

import 'achievement_catalog_page.dart';
import 'achievement_catalog_view_model.dart';
import 'achievement_detail_page.dart';
import 'achievement_detail_view_model.dart';

void openAchievementShare(
  BuildContext context,
  Achievement achievement,
  VoidCallback onSignIn,
) {
  final awardId = achievement.awardId;
  if (awardId == null) return;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => AchievementSharePage(
        name: achievement.name,
        viewModel: getIt<AchievementShareViewModel>(param1: awardId),
        onSignIn: onSignIn,
      ),
    ),
  );
}

Future<void> openAchievementCatalog(
  BuildContext context,
  VoidCallback onSignIn,
) async {
  final model = getIt<AchievementCatalogViewModel>();
  void checkSession() {
    if (model.state.error == UsersError.sessionExpired) onSignIn();
  }

  model.addListener(checkSession);
  model.load();
  final route = MaterialPageRoute<void>(
    builder: (context) => Scaffold(
      body: SafeArea(
        child: AchievementCatalogPage(
          viewModel: model,
          onOpenDetail: (achievement) =>
              _openDetail(context, achievement, onSignIn),
        ),
      ),
    ),
  );
  await Navigator.of(context).push(route);
  await route.completed;
  model.dispose();
}

Future<void> _openDetail(
  BuildContext context,
  Achievement achievement,
  VoidCallback onSignIn,
) async {
  final model = getIt<AchievementDetailViewModel>(param1: achievement);
  void checkSession() {
    if (model.state.error == UsersError.sessionExpired) onSignIn();
  }

  model.addListener(checkSession);
  model.load();
  final route = MaterialPageRoute<void>(
    builder: (context) => Scaffold(
      body: SafeArea(
        child: AchievementDetailPage(
          viewModel: model,
          onShare: (item) => openAchievementShare(context, item, onSignIn),
        ),
      ),
    ),
  );
  await Navigator.of(context).push(route);
  await route.completed;
  model.dispose();
}
