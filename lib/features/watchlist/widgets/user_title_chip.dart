import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/core/theme/custom_colors.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/features/titles/widgets/title_chip.dart';

class UserTitleChip extends TitleChip {
  final double? userRating;

  const UserTitleChip({
    super.key,
    required super.title,
    required super.tmdbListService,
    super.isDimmed,
    this.userRating,
  });

  @override
  State<UserTitleChip> createState() => _UserTitleChipState();
}

class _UserTitleChipState extends TitleChipState<UserTitleChip> {
  @override
  Widget buildContent(BuildContext context, TmdbTitle titleToDisplay) {
    return UserTitleChipContent(
      title: titleToDisplay,
      tmdbListService: widget.tmdbListService,
      userRating: widget.userRating ?? titleToDisplay.rating,
      isDimmed: shouldDim,
      onReturnFromDetails: loadLocalTitle,
    );
  }
}

class UserTitleChipContent extends TitleChipContent {
  final double userRating;

  const UserTitleChipContent({
    super.key,
    required super.title,
    required super.tmdbListService,
    required this.userRating,
    super.onReturnFromDetails,
    super.isDimmed,
  });

  @override
  Widget titleBottomDetails(BuildContext context, TmdbTitle tmdbTitle) {
    final customColors = Theme.of(context).extension<CustomColors>()!;
    final ratingWidgets = buildRatingWidgets(
      context,
      rating: userRating,
      color: customColors.followingUserRatedTitle,
      isCompact: true,
    );

    if (ratingWidgets.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: ratingWidgets),
        ),
      );
    }

    return super.titleBottomDetails(context, tmdbTitle);
  }
}
