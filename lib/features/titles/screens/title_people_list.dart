import 'package:material_ui/material_ui.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/features/people/models/tmdb_person.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';
import 'package:moviescout/features/seasons/models/tmdb_season.dart';
import 'package:moviescout/features/seasons/models/tmdb_episode.dart';
import 'package:moviescout/features/titles/services/tmdb_title_list_service.dart';
import 'package:moviescout/features/people/services/tmdb_person_list_service.dart';
import 'package:moviescout/features/people/widgets/person_list.dart';

class TitlePeopleList extends StatefulWidget {
  final TmdbTitle title;
  final String type;
  final TmdbTitleListService tmdbListService;
  final TmdbSeason? season;
  final TmdbEpisode? episode;

  const TitlePeopleList({
    super.key,
    required this.title,
    required this.type,
    required this.tmdbListService,
    this.season,
    this.episode,
  });

  @override
  State<TitlePeopleList> createState() => _TitlePeopleListState();
}

class _TitlePeopleListState extends State<TitlePeopleList> {
  late TmdbPersonListService _personListService;

  @override
  void initState() {
    super.initState();
    _personListService = TmdbPersonListService(
      title: widget.title,
      roleType: widget.type,
      season: widget.season,
      episode: widget.episode,
    );
  }

  @override
  void dispose() {
    _personListService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final titleType =
        widget.type == PersonAttributes.cast ? loc.cast : loc.crew;

    String appBarTitle = widget.title.name;
    if (widget.episode != null) {
      appBarTitle +=
          ' - ${loc.seasonLabel(widget.episode!.seasonNumber)}, ${loc.episodeLabel(widget.episode!.episodeNumber)}';
    } else if (widget.season != null) {
      appBarTitle += ' - ${loc.seasonLabel(widget.season!.seasonNumber)}';
    }
    appBarTitle += ' - $titleType';

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
      ),
      body: SafeArea(
        top: false,
        child: PersonList(
          personListService: _personListService,
          type: widget.type,
          titleListService: widget.tmdbListService,
          titleContext: widget.title,
          seasonContext: widget.season,
          episodeContext: widget.episode,
        ),
      ),
    );
  }
}
