import 'package:diacritic/diacritic.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/theme/app_radius.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/features/settings/models/tmdb_region.dart';
import 'package:moviescout/features/settings/services/language_service.dart';
import 'package:moviescout/features/settings/services/region_service.dart';
import 'package:moviescout/features/settings/services/tmdb_provider_service.dart';
import 'package:moviescout/core/utils/metadata_translator.dart';
import 'package:moviescout/core/widgets/app_empty_state.dart';
import 'package:moviescout/core/widgets/app_error_view.dart';
import 'package:moviescout/core/widgets/text_filter_widget.dart';
import 'package:provider/provider.dart';

class RegionForm extends StatefulWidget {
  const RegionForm({super.key, required this.currentRegion});

  final String? currentRegion;

  @override
  State<RegionForm> createState() => _RegionFormState();
}

class _RegionFormState extends State<RegionForm> {
  late String? _selectedRegion;
  bool _isLoading = true;
  bool _hasError = false;
  List<TmdbRegion> _allRegions = [];
  List<TmdbRegion> _filteredRegions = [];

  final TextEditingController _filterController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  String _normalize(String s) => removeDiacritics(s.toLowerCase());

  @override
  void initState() {
    super.initState();
    _selectedRegion = widget.currentRegion;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRegions();
    });
  }

  @override
  void dispose() {
    _filterController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _getRegionDisplayName(TmdbRegion region) {
    final localized = MetadataTranslator.translateCountry(
        region.isoCode, LanguageService().currentLanguage);
    if (localized.isNotEmpty && localized != region.isoCode) {
      return localized;
    }
    return region.displayName;
  }

  Future<void> _loadRegions() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    final providerService =
        Provider.of<TmdbProviderService>(context, listen: false);
    final regions = await providerService.getAvailableRegions();
    if (!mounted) return;
    regions.sort((a, b) => _normalize(_getRegionDisplayName(a))
        .compareTo(_normalize(_getRegionDisplayName(b))));
    setState(() {
      _allRegions = regions;
      _hasError = providerService.regionsHasError && regions.isEmpty;
      _isLoading = false;
      _applyFilter();
    });
  }

  void _applyFilter([String? text]) {
    final query = _normalize(text ?? _filterController.text).trim();
    if (query.isEmpty) {
      _filteredRegions = _allRegions;
    } else {
      _filteredRegions = _allRegions.where((region) {
        final localizedName = _getRegionDisplayName(region);
        return _normalize(localizedName).contains(query) ||
            _normalize(region.displayName).contains(query) ||
            _normalize(region.englishName).contains(query) ||
            region.isoCode.toLowerCase().contains(query);
      }).toList();
    }
  }

  Widget _buildRadioTile({required String? value, required String title}) {
    final isSelected = _selectedRegion == value;
    return RadioListTile<String?>(
      value: value,
      title: Text(
        title,
        style: TextStyle(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurface,
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.borderSm,
      ),
      selected: isSelected,
    );
  }

  String? _findRegionName(String? isoCode) {
    if (isoCode == null) return null;
    final localized = MetadataTranslator.translateCountry(
        isoCode, LanguageService().currentLanguage);
    if (localized.isNotEmpty && localized != isoCode) {
      return localized;
    }
    final found = _allRegions.cast<TmdbRegion?>().firstWhere(
          (r) => r?.isoCode.toUpperCase() == isoCode.toUpperCase(),
          orElse: () => null,
        );
    return found?.displayName;
  }

  @override
  Widget build(BuildContext context) {
    final query = _normalize(_filterController.text).trim();
    final autoText = AppLocalizations.of(context)!.regionAuto;
    final regionService = RegionService();
    final detected = regionService.detectedRegion;
    String autoLabel = autoText;
    if (detected != null && detected.isNotEmpty) {
      final name =
          _findRegionName(detected) ?? regionService.getRegionName(detected);
      if (name.isNotEmpty) {
        autoLabel = '$autoText ($name)';
      } else {
        autoLabel = '$autoText ($detected)';
      }
    }
    final showAuto = query.isEmpty || _normalize(autoLabel).contains(query);
    final itemCount = (showAuto ? 1 : 0) + _filteredRegions.length;

    return AlertDialog(
      title: Text(
        AppLocalizations.of(context)!.selectRegion,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.sizeOf(context).height * 0.65,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _hasError
                ? Center(
                    child: SingleChildScrollView(
                      child: AppErrorView(
                        imageHeight: 88.0,
                        title:
                            AppLocalizations.of(context)!.errorMessageGeneric,
                        message:
                            AppLocalizations.of(context)!.networkErrorMessage,
                        onRetry: _loadRegions,
                      ),
                    ),
                  )
                : Column(
                    children: [
                      TextFilterWidget(
                        controller: _filterController,
                        focusNode: _focusNode,
                        hintText: AppLocalizations.of(context)!.searchRegion,
                        height: 36,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        onChanged: (value) {
                          setState(() {
                            _applyFilter(value);
                          });
                        },
                        onCleared: () {
                          setState(() {
                            _applyFilter('');
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: itemCount == 0
                            ? Center(
                                child: SingleChildScrollView(
                                  child: AppEmptyState(
                                    imageAsset: 'assets/empty-search.png',
                                    imageHeight: 88.0,
                                    title: AppLocalizations.of(context)!
                                        .emptyRegionsFound,
                                  ),
                                ),
                              )
                            : RadioGroup<String?>(
                                groupValue: _selectedRegion,
                                onChanged: (newValue) {
                                  setState(() {
                                    _selectedRegion = newValue;
                                  });
                                },
                                child: ListView.separated(
                                  itemCount: itemCount,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: 6),
                                  itemBuilder: (context, index) {
                                    if (showAuto && index == 0) {
                                      return _buildRadioTile(
                                        value: null,
                                        title: autoLabel,
                                      );
                                    }
                                    final regionIndex =
                                        showAuto ? index - 1 : index;
                                    final region =
                                        _filteredRegions[regionIndex];
                                    return _buildRadioTile(
                                      value: region.isoCode,
                                      title: _getRegionDisplayName(region),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ],
                  ),
      ),
      actions: [
        FilledButton.tonal(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        FilledButton(
          onPressed: (_isLoading || _hasError || itemCount == 0)
              ? null
              : () {
                  Navigator.of(context).pop(_selectedRegion);
                },
          child: Text(AppLocalizations.of(context)!.select),
        ),
      ],
    );
  }
}
