import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/theme/app_breakpoints.dart';
import 'package:moviescout/core/theme/app_radius.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/features/titles/models/title_comment.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';

class CommentDialog extends StatefulWidget {
  final TmdbTitle title;
  final TitleComment? initialComment;
  final Future<bool> Function(String comment, bool isPublic) onSave;
  final Future<bool> Function()? onDelete;

  const CommentDialog({
    super.key,
    required this.title,
    this.initialComment,
    required this.onSave,
    this.onDelete,
  });

  static Future<void> show(
    BuildContext context, {
    required TmdbTitle title,
    TitleComment? initialComment,
    required Future<bool> Function(String comment, bool isPublic) onSave,
    Future<bool> Function()? onDelete,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => CommentDialog(
          title: title,
          initialComment: initialComment,
          onSave: onSave,
          onDelete: onDelete,
        ),
      ),
    );
  }

  @override
  State<CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<CommentDialog> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  Animation<double>? _routeAnimation;
  bool _focusRequested = false;
  bool _isLoading = false;
  late final String _initialText;
  late final bool _initialIsPublic;
  late bool _isPublic;

  bool get _isEditing => widget.initialComment != null;

  bool get _hasChanges =>
      _controller.text.trim() != _initialText.trim() ||
      _isPublic != _initialIsPublic;

  bool get _canSave => _controller.text.trim().isNotEmpty && _hasChanges;

  bool get _hasText => _controller.text.isNotEmpty;

  bool get _hasUnsavedChanges =>
      _isEditing ? _hasChanges : _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _initialText = widget.initialComment?.comment ?? '';
    _initialIsPublic = widget.initialComment?.isPublic ?? false;
    _controller = TextEditingController(text: _initialText);
    _isPublic = _initialIsPublic;
    _controller.addListener(_handleTextChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_focusRequested) {
      final animation = ModalRoute.of(context)?.animation;
      if (animation == null || animation.isCompleted) {
        _focusRequested = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focusNode.requestFocus();
        });
      } else if (_routeAnimation != animation) {
        _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
        _routeAnimation = animation;
        animation.addStatusListener(_handleRouteAnimationStatus);
      }
    }
  }

  void _handleRouteAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_focusRequested) {
      _focusRequested = true;
      _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
      if (mounted) {
        _focusNode.requestFocus();
      }
    }
  }

  void _handleTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_handleRouteAnimationStatus);
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || !_hasChanges || _isLoading) return;

    setState(() => _isLoading = true);
    try {
      final saved = await widget.onSave(text, _isPublic);
      if (saved && mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleClose() async {
    if (_isLoading) return;
    if (!_hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }

    final discard = await _showDiscardConfirmation(
      context,
      AppLocalizations.of(context)!,
    );
    if (discard == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmDelete() async {
    final loc = AppLocalizations.of(context)!;
    final confirm = await _showDeleteConfirmation(context, loc);

    if (confirm == true && mounted && widget.onDelete != null) {
      setState(() => _isLoading = true);
      try {
        final deleted = await widget.onDelete!();
        if (deleted && mounted) {
          Navigator.of(context).pop();
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<bool?> _showDiscardConfirmation(
    BuildContext context,
    AppLocalizations loc,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.discardChangesTitle),
        content: Text(loc.discardChangesMessage),
        actions: [
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.discard),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation(
    BuildContext context,
    AppLocalizations loc,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.deleteComment),
        content: Text(loc.deleteCommentConfirm),
        actions: [
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return PopScope(
      canPop: !_isLoading && !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isLoading) {
          _handleClose();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _isLoading ? null : _handleClose,
          ),
          title: _dialogTitle(loc),
          actions: _dialogActions(loc),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _dialogContent(loc),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogTitle(AppLocalizations loc) {
    return Text(_isEditing ? loc.editComment : loc.addComment);
  }

  Widget _dialogContent(AppLocalizations loc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _dialogContentHeader(loc),
        const SizedBox(height: AppSpacing.md),
        Expanded(child: _commentInputField(loc)),
        const SizedBox(height: AppSpacing.md),
        _visibilitySwitch(loc),
      ],
    );
  }

  Widget _visibilitySwitch(AppLocalizations loc) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: AppRadius.borderSm,
        border: Border.all(
          color: _isPublic
              ? theme.colorScheme.primary.withValues(alpha: 0.5)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: SwitchListTile(
        dense: true,
        secondary: Icon(
          _isPublic ? Icons.public : Icons.lock_outline,
          color: _isPublic
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        ),
        title: Text(
          _isPublic ? loc.publicCommentTitle : loc.privateCommentTitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          _isPublic ? loc.publicCommentSubtitle : loc.privateCommentSubtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        value: _isPublic,
        onChanged: _isLoading
            ? null
            : (value) {
                setState(() {
                  _isPublic = value;
                });
              },
      ),
    );
  }

  Widget _dialogContentHeader(AppLocalizations loc) {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.title.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          icon: const Icon(Icons.clear, size: 18),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
          onPressed:
              (_hasText && !_isLoading) ? () => _controller.clear() : null,
        ),
      ],
    );
  }

  Widget _commentInputField(AppLocalizations loc) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: !_isLoading,
      expands: true,
      maxLines: null,
      minLines: null,
      maxLength: 1000,
      textAlignVertical: TextAlignVertical.top,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: loc.writeComment,
        border: const OutlineInputBorder(),
      ),
    );
  }

  List<Widget> _dialogActions(AppLocalizations loc) {
    return [
      if (_isEditing && widget.onDelete != null) _deleteButton(loc),
      Padding(
        padding: const EdgeInsets.only(right: AppSpacing.sm),
        child: _saveButton(loc),
      ),
    ];
  }

  Widget _deleteButton(AppLocalizations loc) {
    return IconButton(
      icon: Icon(
        Icons.delete_outline,
        color: Theme.of(context).colorScheme.error,
      ),
      tooltip: loc.deleteComment,
      onPressed: _isLoading ? null : _confirmDelete,
    );
  }

  Widget _saveButton(AppLocalizations loc) {
    return FilledButton(
      onPressed: (_canSave && !_isLoading) ? _submit : null,
      child: _isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(loc.save),
    );
  }
}
