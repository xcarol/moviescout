import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/navigation/app_navigator.dart';
import 'package:moviescout/core/theme/app_dimensions.dart';
import 'package:moviescout/core/theme/app_radius.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/core/theme/custom_colors.dart';
import 'package:moviescout/core/utils/metadata_translator.dart';
import 'package:moviescout/core/utils/ui_utils.dart';
import 'package:moviescout/features/people/models/tmdb_person.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/features/titles/widgets/title_card.dart';

extension TmdbTitleRoleTranslation on TmdbTitle {
  String localizedJob(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return MetadataTranslator.translateJob(job, locale);
  }

  String localizedDepartment(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return MetadataTranslator.translateDepartment(department, locale);
  }

  String getRoleString(BuildContext context,
      {PersonTitleRole role = PersonTitleRole.character}) {
    if (role == PersonTitleRole.crew) {
      if (job.isNotEmpty) return localizedJob(context);
      if (department.isNotEmpty) return localizedDepartment(context);
      if (character.isNotEmpty) return character;
      return '';
    }

    if (character.isNotEmpty) return character;
    if (job.isNotEmpty) return localizedJob(context);
    if (department.isNotEmpty) return localizedDepartment(context);
    return '';
  }
}

class PersonTitleChip extends TitleCard {
  final TmdbTitle _title;
  final PersonTitleRole role;

  const PersonTitleChip({
    super.key,
    required super.title,
    required super.tmdbListService,
    this.role = PersonTitleRole.character,
  }) : _title = title;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final clampedScale = UiUtils.clampedTextScale(context);

    return MediaQuery(
      data: mediaQuery.copyWith(textScaler: TextScaler.linear(clampedScale)),
      child: RepaintBoundary(
        child: SizedBox(
          width: AppDimensions.titleChipWidth,
          child: Card(
            color:
                Theme.of(context).extension<CustomColors>()!.chipCardBackground,
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.chip,
            ),
            child: InkWell(
              onTap: () async {
                await context.toTitleDetails(_title, tmdbListService);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  titlePoster(
                    _title.posterPath,
                    fallbackType: _title.isMovie
                        ? PosterFallbackType.movie
                        : PosterFallbackType.tvShow,
                  ),
                  Flexible(
                    fit: FlexFit.loose,
                    child: Padding(
                      padding: AppSpacing.edgeInsetsAllSm,
                      child: _personTitleDetails(context, _title),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _personTitleDetails(BuildContext context, TmdbTitle tmdbTitle) {
    final theme = Theme.of(context);
    final roleText = tmdbTitle.getRoleString(context, role: role);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          tmdbTitle.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        if (roleText.isNotEmpty) ...[
          AppSpacing.gapXxs,
          Text(
            roleText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
