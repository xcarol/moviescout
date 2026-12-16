import 'package:material_ui/material_ui.dart';
import 'package:moviescout/core/theme/app_breakpoints.dart';
import 'package:moviescout/core/theme/app_spacing.dart';
import 'package:moviescout/l10n/app_localizations.dart';
import 'package:moviescout/features/titles/models/title_comment.dart';
import 'package:moviescout/features/titles/models/tmdb_title.dart';

class CommentDialog extends StatefulWidget {
  final TmdbTitle title;
  final TitleComment? initialComment;
  final Future<void> Function(String comment) onSave;
  final Future<void> Function()? onDelete;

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
    required Future<void> Function(String comment) onSave,
    Future<void> Function()? onDelete,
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
  late bool _canSave;
  late bool _hasText;

  bool get _isEditing => widget.initialComment != null;

  @override
  void initState() {
    super.initState();
    final initialText = widget.initialComment?.comment ?? '';
    _controller = TextEditingController(text: initialText);
    _canSave = initialText.trim().isNotEmpty;
    _hasText = initialText.isNotEmpty;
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
    final canSave = _controller.text.trim().isNotEmpty;
    final hasText = _controller.text.isNotEmpty;
    if (canSave != _canSave || hasText != _hasText) {
      setState(() {
        _canSave = canSave;
        _hasText = hasText;
      });
    }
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
    if (text.isEmpty || _isLoading) return;

    setState(() => _isLoading = true);
    try {
      await widget.onSave(text);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final loc = AppLocalizations.of(context)!;
    final confirm = await _showDeleteConfirmation(context, loc);

    if (confirm == true && mounted && widget.onDelete != null) {
      setState(() => _isLoading = true);
      try {
        await widget.onDelete!();
        if (mounted) {
          Navigator.of(context).pop();
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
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
      canPop: !_isLoading,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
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
      ],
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
