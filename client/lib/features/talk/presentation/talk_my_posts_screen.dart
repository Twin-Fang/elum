import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/router/pop_or_home.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/app_reveal.dart';
import '../../../core/widgets/elum_empty_state.dart';
import '../../../core/widgets/elum_error_view.dart';
import '../../../core/widgets/elum_scaffold.dart';
import '../../../core/widgets/elum_pull_to_refresh.dart';
import '../../../core/widgets/elum_state_body.dart';
import '../../../core/widgets/elum_state_icon.dart';
import '../../../core/widgets/elum_toast.dart';
import '../../../core/widgets/show_failure.dart';
import '../../../core/widgets/scroll_near_end.dart';
import '../application/talk_feed_controller.dart';
import '../application/talk_my_posts_controller.dart';
import '../domain/talk_post.dart';
import '../domain/talk_screen_codes.dart';
import 'widgets/talk_delete_dialogs.dart';
import 'widgets/talk_hidden_post_sheet.dart';
import 'widgets/talk_list_end_state.dart';
import 'widgets/talk_post_card.dart';

/// 내가 쓴 글 (내 정보 > 내가 쓴 글): 내가 이야기에 올린 글을 최신순으로, 카드를 누르면 글 상세
/// 상태: 받는 중 / 0건(일과 나누기로) / 첫 쪽 실패(다시 하기 + 에러 코드) / 목록 (더 받기 실패는 끝 줄)
class TalkMyPostsScreen extends ConsumerStatefulWidget {
  const TalkMyPostsScreen({super.key});

  @override
  ConsumerState<TalkMyPostsScreen> createState() => _TalkMyPostsScreenState();
}

class _TalkMyPostsScreenState extends ConsumerState<TalkMyPostsScreen> {
  final _scrollController = ScrollController();


  /// 목록 위아래 · 카드 사이 (피드와 같은 8)
  static const _listPadV = 16.0;
  static const _cardGap = 8.0;

  /// 들어올 때 차례로 떠오르는 첫 카드 수 (첫 화면에 보이는 만큼)
  static const _revealedCardCount = 4;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreNearEnd);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_loadMoreNearEnd)
      ..dispose();
    super.dispose();
  }

  void _loadMoreNearEnd() {
    if (_scrollController.isNearListEnd) {
      ref.read(talkMyPostsControllerProvider.notifier).loadMore();
    }
  }

  /// 가려진 글은 상세가 없어 사유 시트를, 나머지는 상세를 연다
  void _openPost(TalkPostSummary post) {
    if (post.isHidden) {
      _openHiddenPost(post);
      return;
    }
    context.push(Routes.guardianTalkPostOf(post.id));
  }

  /// 사유 시트 > 확인 > 내리기 > 토스트 (상세의 내리기와 같은 확인 창·문구)
  Future<void> _openHiddenPost(TalkPostSummary post) async {
    final shouldTakeDown = await showTalkHiddenPostSheet(context, post);
    if (!shouldTakeDown || !mounted) return;
    final isConfirmed = await confirmTalkTakeDown(context);
    if (!isConfirmed || !mounted) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await ref.read(talkMyPostsControllerProvider.notifier).delete(post.id);
    } catch (e) {
      if (!mounted) return;
      await showFailure(
        context,
        e,
        title: l10n.talkTakeDownFailedTitle,
        fallback: l10n.talkFailedFallback,
        fallbackCode: TalkScreenCodes.managePost,
      );
      return;
    }
    showElumToastOn(
      messenger,
      l10n.talkTakeDownDone,
      state: ElumStateKind.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final myPosts = ref.watch(talkMyPostsControllerProvider);

    return ElumScaffold.subPage(
      onBack: context.popOrHome,
      title: l10n.talkMyPostsTitle,
      horizontalPadding: 16,
      child: switch (myPosts) {
        AsyncData(value: final state) when state.items.isEmpty =>
          ElumStateBody(
            child: ElumEmptyState(
              illustrationAsset: AppAssets.emptyStateNoRoutines,
              title: l10n.talkMyPostsEmpty,
              actionLabel: l10n.talkMyPostsEmptyAction,
              onAction: () => context.push(Routes.guardianTalkShare),
            ),
          ),
        AsyncData(value: final state) => _list(state),
        AsyncError(:final error) => ElumStateBody(
          child: ElumErrorView.failure(
            error,
            fallback: l10n.talkMyPostsFailed,
            fallbackCode: TalkScreenCodes.myPosts,
            onRetry: () => ref.invalidate(talkMyPostsControllerProvider),
          ),
        ),
        _ => const ElumStateBody.loading(),
      },
    );
  }

  /// 당겨서 새로고침: 실패하면 보던 목록은 두고 실패 팝업만 (피드와 같은 결)
  Future<void> _refresh() =>
      ref.read(talkMyPostsControllerProvider.notifier).refresh();

  Widget _list(TalkFeedState state) {
    return ElumPullToRefresh(
      onRefresh: _refresh,
      failureMessage: context.l10n.talkMyPostsFailed,
      failureCode: TalkScreenCodes.myPosts,
      child: ListView(
        controller: _scrollController,
        physics: ElumPullToRefresh.physics,
        padding: EdgeInsets.symmetric(vertical: _listPadV.h),
        children: [
          for (var index = 0; index < state.items.length; index++)
            _postCard(state.items[index], index),
          TalkListEndState(
            isLoadingMore: state.isLoadingMore,
            hasLoadMoreFailed: state.hasLoadMoreFailed,
            onRetryPressed:
                ref.read(talkMyPostsControllerProvider.notifier).retryLoadMore,
          ),
        ],
      ),
    );
  }

  /// 글 카드 한 장. 첫 화면 카드만 차례로 떠오르고 더 받아 붙는 카드는 바로 보인다
  Widget _postCard(TalkPostSummary post, int index) {
    final card = Padding(
      padding: EdgeInsets.only(bottom: _cardGap.h),
      child: TalkPostCard(post: post, onTap: () => _openPost(post)),
    );
    if (index >= _revealedCardCount) {
      return KeyedSubtree(key: ValueKey(post.id), child: card);
    }
    return AppReveal(key: ValueKey(post.id), index: index, child: card);
  }
}
