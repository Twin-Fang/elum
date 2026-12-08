import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/theme_context_ext.dart';
import '../../../../core/widgets/app_reveal.dart';
import '../../domain/talk_post.dart';
import 'talk_category_badge.dart';
import 'talk_detail_parts.dart';
import 'talk_step_cards.dart';

/// 상세 본문 (시안 1783:7172 · 1813:7718): 분류 · 카드 수 칩 > 제목 > 작성 정보 > 한마디
/// > 보기 전환 > 카드(크게 보기 | 한 눈에 보기) > 도움돼요 칩 · 가져감 숫자 (링크 글은 카드까지)
/// `일과로 가져오기` 는 스크롤 없이 보이게 화면 아래 고정 (talk_detail_screen.dart, #1301)
/// 보기 전환은 기기에 기억한다 (다른 글·다시 들어와도 마지막 선택, #959)
class TalkDetailBody extends ConsumerStatefulWidget {
  const TalkDetailBody({
    super.key,
    required this.post,
    required this.onHelpfulPressed,
  });

  final TalkPostDetail post;
  final VoidCallback onHelpfulPressed;

  @override
  ConsumerState<TalkDetailBody> createState() => _TalkDetailBodyState();
}

class _TalkDetailBodyState extends ConsumerState<TalkDetailBody> {
  late bool _isGridView = ref.read(localStorageProvider).isTalkGridView;

  /// 머리 줄 > 칩 > 제목 > 작성 정보 > 한마디 > 전환 칩 > 카드 > 도움돼요 간격 (시안 20 · 12 · 12 · 24 · 24 · 24 · 32)
  /// 제목 > 작성 정보는 8: 제목 줄 높이 1.2 가 시안(1.0)보다 4 높아 그만큼 뺀다
  static const _headerToChips = 20.0;
  static const _chipGap = 8.0;
  static const _chipsToTitle = 12.0;
  static const _titleToPosted = 8.0;
  static const _postedToNote = 24.0;
  static const _noteToToggle = 24.0;
  static const _toggleToCards = 24.0;
  static const _cardsToHelpful = 32.0;

  /// 도움돼요 칩 > 가져감 숫자 (시안 16)
  static const _helpfulToImportCount = 16.0;

  /// 보기 전환 > 기기에 저장 (저장 실패해도 화면 전환은 유지)
  void _toggleView() {
    setState(() => _isGridView = !_isGridView);
    unawaited(ref.read(localStorageProvider).setTalkGridView(_isGridView));
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final l10n = context.l10n;
    final colors = context.colors;
    final typo = context.typo;
    final space = context.space;
    final category = post.category;
    final note = post.note;
    final textInset = EdgeInsets.symmetric(horizontal: space.titleInsetH.w);

    // 들어올 때 칩 > 제목 > 작성 정보 > 한마디 > 카드 > 도움돼요가 차례로 (빈 간격은 순번에서 뺌)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: revealInOrder([
        SizedBox(height: _headerToChips.h),
        // 분류 · 카드 수 칩 (분류 없는 글은 카드 수만)
        Padding(
          padding: textInset,
          child: Row(
            children: [
              if (category != null) ...[
                TalkCategoryBadge(label: category.labelOf(l10n)),
                SizedBox(width: _chipGap.w),
              ],
              TalkCategoryBadge(
                label: l10n.talkDetailCardCountChip(post.stepCount),
                iconAsset: AppAssets.iconPlayingCards,
              ),
            ],
          ),
        ),
        SizedBox(height: _chipsToTitle.h),
        Padding(
          padding: textInset,
          child: Text(
            post.title,
            style: typo.talkDetailTitle.copyWith(color: colors.talkTitleText),
          ),
        ),
        SizedBox(height: _titleToPosted.h),
        Padding(
          padding: textInset,
          child: TalkDetailPostedRow(
            authorName: post.authorNickname ?? l10n.talkAuthorFallback,
            createdAt: post.createdAt,
          ),
        ),
        // 한마디 전문 (없으면 줄째 뺀다)
        if (note != null && note.isNotEmpty) ...[
          SizedBox(height: _postedToNote.h),
          Padding(
            padding: textInset,
            child: Text(
              note,
              style: typo.talkDetailNote.copyWith(color: colors.talkTitleText),
            ),
          ),
        ],
        SizedBox(height: _noteToToggle.h),
        Padding(
          padding: textInset,
          child: Align(
            alignment: Alignment.centerRight,
            child: TalkDetailViewToggle(
              isGridView: _isGridView,
              onToggled: _toggleView,
            ),
          ),
        ),
        SizedBox(height: _toggleToCards.h),
        // 보기를 바꾸면 카드가 툭 바뀌지 않게 서서히
        AnimatedSwitcher(
          duration: AppMotion.fast,
          child: TalkStepCards(
            key: ValueKey(_isGridView),
            postId: post.id,
            steps: post.steps,
            isGridView: _isGridView,
          ),
        ),
        // 도움돼요 칩 · 가져감 숫자 (댓글 수는 아래 댓글 머리에, 링크 글은 반응이 없어 뺀다)
        if (!post.isLinkOnly) ...[
          SizedBox(height: _cardsToHelpful.h),
          Padding(
            padding: textInset,
            child: Row(
              children: [
                TalkHelpfulButton(
                  count: post.helpfulCount,
                  isSelected: post.isHelpfulByMe,
                  onPressed: widget.onHelpfulPressed,
                ),
                SizedBox(width: _helpfulToImportCount.w),
                TalkImportCountLabel(count: post.importCount),
              ],
            ),
          ),
        ],
      ]),
    );
  }
}
