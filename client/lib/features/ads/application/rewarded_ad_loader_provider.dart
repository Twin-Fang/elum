import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/google_rewarded_ad_loader.dart';
import '../domain/rewarded_ad_loader.dart';

final rewardedAdLoaderProvider = Provider<RewardedAdLoader>(
  (ref) => GoogleRewardedAdLoader(),
);
