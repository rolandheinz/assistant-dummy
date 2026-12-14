// Acronyms page (sidebar): the user adds acronyms (several at once in one field)
// with a language and context, and browses everything they've provided,
// either grouped by acronym (one group = one cluster) or as a table.

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/acronym.dart';
import '../data/sample_data.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_components.dart';
import '../widgets/da_dialogs.dart';

enum _View { grouped, table }

class AcronymsSection extends StatefulWidget {
  const AcronymsSection({super.key});
  @override
  State<AcronymsSection> createState() => _AcronymsSectionState();
}

class _AcronymsSectionState extends State<AcronymsSection> {
  final _search = TextEditingController();
  String _query = '';
  String _language = 'all';
  _View _view = _View.grouped;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Acronym a) {
    if (_language != 'all' && a.language != _language) return false;
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return a.acronym.toLowerCase().contains(q) || a.meaning.toLowerCase().contains(q) || a.context.toLowerCase().contains(q);
  }

  Future<void> _add({String? prefill}) async {
    final state = AppStateScope.of(context);
    final result = await showAddAcronymsDialog(context, existing: state.acronyms, prefill: prefill);
    if (result == null || !mounted) return;
    state.saveAcronyms(result.added);
    final n = result.added.length;
    final added = n == 1 ? '“${result.added.first.acronym}” added' : '$n acronyms added';
    showDaToast(context, result.skipped == 0 ? added : '$added · ${result.skipped} already existed');
  }

  Future<void> _edit(Acronym entry) async {
    final state = AppStateScope.of(context);
    final saved = await showEditAcronymDialog(context, entry: entry, existing: state.acronyms);
    if (saved == null || !mounted) return;
    state.saveAcronym(saved);
    showDaToast(context, 'Changes saved');
  }

  void _delete(Acronym a) {
    final state = AppStateScope.of(context);
    state.removeAcronym(a.id);
    showDaToast(context, '“${a.acronym}” deleted', actionLabel: 'Undo', onAction: () => state.saveAcronym(a));
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final state = AppStateScope.of(context);
    final all = state.acronyms;
    final usedLanguages = {for (final a in all) a.language};
    // The filtered language may disappear after a delete: fall back to all.
    if (!usedLanguages.contains(_language)) _language = 'all';
    final shown = all.where(_matches).toList()
      ..sort((a, b) {
        final k = a.clusterKey.compareTo(b.clusterKey);
        return k != 0 ? k : a.createdAt.compareTo(b.createdAt);
      });
    final clusterCount = {for (final a in all) a.clusterKey}.length;

    final header = Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: DaSpace.s3, runSpacing: DaSpace.s3, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('Your acronyms', style: DaType.heading.copyWith(color: c.textPrimary)),
        Text(
          all.isEmpty
              ? 'Teach K what your acronyms mean. One acronym can have several meanings.'
              : '${all.length} ${all.length == 1 ? 'entry' : 'entries'} for $clusterCount ${clusterCount == 1 ? 'acronym' : 'acronyms'}',
          style: DaType.caption.copyWith(color: c.textMuted),
        ),
      ]),
      Wrap(spacing: DaSpace.s2, children: [
        if (all.isNotEmpty && !sampleAcronyms.every((s) => all.any((a) => a.id == s.id)))
          TextButton(onPressed: state.loadExampleAcronyms, child: const Text('Load examples')),
        FilledButton.icon(onPressed: () => _add(), icon: const Icon(Icons.add_rounded), label: const Text('Add acronyms')),
      ]),
    ]);

    if (all.isEmpty) {
      return DaCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          header,
          const SizedBox(height: DaSpace.s5),
          DaEmptyState(
            icon: Icons.translate_rounded,
            title: 'No acronyms yet',
            body: 'Add acronyms with their language and where they’re used. K uses them in transcripts and recaps.',
            action: Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, alignment: WrapAlignment.center, children: [
              OutlinedButton.icon(onPressed: () => _add(), icon: const Icon(Icons.add_rounded), label: const Text('Add acronyms')),
              TextButton(onPressed: state.loadExampleAcronyms, child: const Text('Load examples')),
            ]),
          ),
        ]),
      );
    }

    final filters = Wrap(spacing: DaSpace.s3, runSpacing: DaSpace.s3, crossAxisAlignment: WrapCrossAlignment.center, children: [
      SizedBox(
        width: 300,
        child: TextField(
          controller: _search,
          onChanged: (v) => setState(() => _query = v.trim()),
          decoration: InputDecoration(
            hintText: 'Search acronym, meaning or context',
            prefixIcon: const Icon(Icons.search_rounded, size: 18),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded, size: 16),
                    onPressed: () => setState(() {
                      _search.clear();
                      _query = '';
                    }),
                  ),
          ),
        ),
      ),
      SizedBox(
        width: 190,
        child: DropdownButtonFormField<String>(
          isExpanded: true,
          style: DaType.body.copyWith(color: c.textPrimary),
          key: ValueKey(_language),
          initialValue: _language,
          items: [
            const DropdownMenuItem(value: 'all', child: Text('All languages')),
            for (final e in acronymLanguages.entries)
              if (usedLanguages.contains(e.key)) DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: (v) => setState(() => _language = v ?? 'all'),
        ),
      ),
      SegmentedButton<_View>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: _View.grouped, icon: Icon(Icons.view_agenda_outlined, size: 16), label: Text('Grouped')),
          ButtonSegment(value: _View.table, icon: Icon(Icons.table_rows_outlined, size: 16), label: Text('Table')),
        ],
        selected: {_view},
        onSelectionChanged: (s) => setState(() => _view = s.first),
      ),
    ]);

    final Widget content;
    if (shown.isEmpty) {
      content = Padding(
        padding: const EdgeInsets.symmetric(vertical: DaSpace.s6),
        child: Text('No acronyms match your search.', textAlign: TextAlign.center, style: DaType.body.copyWith(color: c.textMuted)),
      );
    } else if (_view == _View.table) {
      content = _AcronymTable(entries: shown, onEdit: _edit, onDelete: _delete);
    } else {
      final clusters = <String, List<Acronym>>{};
      for (final a in shown) {
        clusters.putIfAbsent(a.clusterKey, () => []).add(a);
      }
      content = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final group in clusters.values)
          _Cluster(entries: group, onAdd: () => _add(prefill: '${group.first.acronym} = '), onEdit: _edit, onDelete: _delete),
      ]);
    }

    return DaCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        header,
        const SizedBox(height: DaSpace.s5),
        filters,
        const SizedBox(height: DaSpace.s4),
        content,
      ]),
    );
  }
}

String _languageCode(Acronym a) => a.language == 'other' ? 'Other' : a.language.toUpperCase();

Widget _entryMenu(Acronym a, ValueChanged<Acronym> onEdit, ValueChanged<Acronym> onDelete) => PopupMenuButton<String>(
      tooltip: 'More',
      icon: const Icon(Icons.more_horiz_rounded, size: 18),
      onSelected: (v) => v == 'edit' ? onEdit(a) : onDelete(a),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    );

/// One acronym and all its meanings.
class _Cluster extends StatelessWidget {
  const _Cluster({required this.entries, required this.onAdd, required this.onEdit, required this.onDelete});
  final List<Acronym> entries;
  final VoidCallback onAdd;
  final ValueChanged<Acronym> onEdit;
  final ValueChanged<Acronym> onDelete;

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final compact = MediaQuery.sizeOf(context).width < DaLayout.breakpointCompact;
    final title = Row(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: Text(entries.first.acronym, style: DaType.heading.copyWith(color: c.textPrimary))),
      if (entries.length > 1) ...[const SizedBox(width: DaSpace.s2), DaCount(entries.length)],
    ]);
    final list = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final a in entries)
        Padding(
          padding: const EdgeInsets.only(bottom: DaSpace.s2),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                a.meaning.isEmpty
                    ? Text('No meaning given', style: DaType.body.copyWith(color: c.textMuted, fontStyle: FontStyle.italic))
                    : Text(a.meaning, style: DaType.body.copyWith(color: c.textPrimary)),
                if (a.context.isNotEmpty) Text(a.context, style: DaType.caption.copyWith(color: c.textMuted)),
              ]),
            ),
            const SizedBox(width: DaSpace.s2),
            Tooltip(message: a.languageLabel, child: DaChip(_languageCode(a))),
            _entryMenu(a, onEdit, onDelete),
          ]),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Add another meaning')),
      ),
    ]);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: DaSpace.s4),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderSubtle))),
      child: compact
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [title, const SizedBox(height: DaSpace.s2), list])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 140, child: Padding(padding: const EdgeInsets.only(top: 2), child: title)),
              Expanded(child: list),
            ]),
    );
  }
}

/// Every entry as one row. Scrolls sideways on narrow screens.
class _AcronymTable extends StatelessWidget {
  const _AcronymTable({required this.entries, required this.onEdit, required this.onDelete});
  final List<Acronym> entries;
  final ValueChanged<Acronym> onEdit;
  final ValueChanged<Acronym> onDelete;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  static String _date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final head = DaType.caption.copyWith(color: c.textMuted, fontWeight: FontWeight.w600);
    final body = DaType.body.copyWith(color: c.textPrimary);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: DataTable(
            headingRowHeight: 40,
            dataRowMinHeight: 44,
            dataRowMaxHeight: 64,
            horizontalMargin: 0,
            columnSpacing: DaSpace.s5,
            dividerThickness: 1,
            border: TableBorder(horizontalInside: BorderSide(color: c.borderSubtle), top: BorderSide(color: c.borderSubtle)),
            headingTextStyle: head,
            dataTextStyle: body,
            columns: const [
              DataColumn(label: Text('Acronym')),
              DataColumn(label: Text('Meaning')),
              DataColumn(label: Text('Language')),
              DataColumn(label: Text('Context')),
              DataColumn(label: Text('Added')),
              DataColumn(label: SizedBox.shrink()),
            ],
            rows: [
              for (final a in entries)
                DataRow(cells: [
                  DataCell(Text(a.acronym, style: body.copyWith(fontWeight: FontWeight.w600))),
                  DataCell(ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: a.meaning.isEmpty ? Text('—', style: body.copyWith(color: c.textMuted)) : Text(a.meaning),
                  )),
                  DataCell(Tooltip(message: a.languageLabel, child: DaChip(_languageCode(a)))),
                  DataCell(ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(a.context, maxLines: 2, overflow: TextOverflow.ellipsis, style: DaType.caption.copyWith(color: c.textMuted)),
                  )),
                  DataCell(Text(_date(a.createdAt), style: DaType.caption.copyWith(color: c.textMuted))),
                  DataCell(_entryMenu(a, onEdit, onDelete)),
                ]),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Add dialog: several acronyms in one field
// ---------------------------------------------------------------------------

/// Result of [showAddAcronymsDialog]: the new entries, and how many were
/// left out because they already existed.
typedef AddAcronymsResult = ({List<Acronym> added, int skipped});

/// One line of the add field, parsed.
typedef ParsedAcronym = ({String acronym, String meaning});

/// Splits the field into entries. Separators: new line, comma, semicolon.
/// A meaning can follow after "=" or ":", e.g. "KW = Kalenderwoche".
List<ParsedAcronym> parseAcronymInput(String text) => [
      for (final part in text.split(RegExp(r'[\n,;]')))
        if (part.trim().isNotEmpty)
          () {
            final m = RegExp(r'^\s*([^=:]+?)\s*(?:[=:]\s*(.*))?$').firstMatch(part)!;
            return (acronym: m.group(1)!.trim(), meaning: (m.group(2) ?? '').trim());
          }(),
    ];

Future<AddAcronymsResult?> showAddAcronymsDialog(BuildContext context, {required List<Acronym> existing, String? prefill}) =>
    showDialog<AddAcronymsResult>(context: context, builder: (_) => _AddAcronymsDialog(existing: existing, prefill: prefill));

class _AddAcronymsDialog extends StatefulWidget {
  const _AddAcronymsDialog({required this.existing, this.prefill});
  final List<Acronym> existing;
  final String? prefill;
  @override
  State<_AddAcronymsDialog> createState() => _AddAcronymsDialogState();
}

class _AddAcronymsDialogState extends State<_AddAcronymsDialog> {
  late final _input = TextEditingController(text: widget.prefill ?? '');
  final _context = TextEditingController();
  String _language = 'en';
  bool _submitted = false;

  @override
  void dispose() {
    _input.dispose();
    _context.dispose();
    super.dispose();
  }

  List<ParsedAcronym> get _parsed => parseAcronymInput(_input.text);

  bool _exists(ParsedAcronym p) => widget.existing.any((e) =>
      e.clusterKey == Acronym.normalize(p.acronym) && e.language == _language && e.meaning.toLowerCase() == p.meaning.toLowerCase());

  String? get _inputError => _submitted && _parsed.isEmpty ? 'Enter at least one acronym.' : null;
  String? get _contextError => _submitted && _context.text.trim().isEmpty ? 'Say where these acronyms are used, so K can tell meanings apart.' : null;

  void _save() {
    setState(() => _submitted = true);
    if (_inputError != null || _contextError != null) return;
    final now = DateTime.now();
    final seen = <String>{};
    final added = <Acronym>[];
    var skipped = 0;
    for (final (i, p) in _parsed.indexed) {
      final key = '${Acronym.normalize(p.acronym)}|${p.meaning.toLowerCase()}';
      if (_exists(p) || !seen.add(key)) {
        skipped++;
        continue;
      }
      added.add(Acronym(
        id: '${now.microsecondsSinceEpoch}-$i',
        acronym: p.acronym,
        meaning: p.meaning,
        language: _language,
        context: _context.text.trim(),
        createdAt: now,
      ));
    }
    Navigator.of(context).pop((added: added, skipped: skipped));
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    final parsed = _parsed;
    void changed(_) => setState(() {});
    return DaDialog(
      title: 'Add acronyms',
      subtitle: 'Add one or many at once. Language and context apply to all of them.',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Acronyms', style: DaType.fieldLabel),
        const SizedBox(height: 6),
        TextField(
          controller: _input,
          autofocus: true,
          minLines: 4,
          maxLines: 8,
          onChanged: changed,
          style: DaType.body.copyWith(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: 'KW = Kalenderwoche\nARR = Annual recurring revenue\nGTM, OKR, QBR',
            helperText: 'One per line or separated by commas. Add the meaning after “=”, if you like.',
            helperMaxLines: 2,
            errorText: _inputError,
          ),
        ),
        if (parsed.isNotEmpty) ...[
          const SizedBox(height: DaSpace.s3),
          Text('${parsed.length} ${parsed.length == 1 ? 'acronym' : 'acronyms'} to add', style: DaType.caption.copyWith(color: c.textMuted)),
          const SizedBox(height: DaSpace.s2),
          Wrap(spacing: DaSpace.s2, runSpacing: DaSpace.s2, children: [
            for (final p in parsed)
              _exists(p)
                  ? Tooltip(message: 'Already saved', child: DaChip(p.acronym, tone: DaChipTone.dashed))
                  : Tooltip(message: p.meaning.isEmpty ? 'No meaning given' : p.meaning, child: DaChip(p.acronym)),
          ]),
        ],
        const SizedBox(height: DaSpace.s4),
        const Text('Language', style: DaType.fieldLabel),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _language,
          items: [for (final e in acronymLanguages.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
          onChanged: (v) => setState(() => _language = v ?? _language),
        ),
        const SizedBox(height: DaSpace.s4),
        DaField(
          label: 'Context',
          controller: _context,
          hint: 'Where they’re used, e.g. “Project planning and status meetings”',
          errorText: _contextError,
          maxLines: 3,
          onChanged: changed,
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: _save,
          child: Text(parsed.length > 1 ? 'Add ${parsed.length} acronyms' : 'Add acronym'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Edit dialog: one entry
// ---------------------------------------------------------------------------

Future<Acronym?> showEditAcronymDialog(BuildContext context, {required Acronym entry, required List<Acronym> existing}) =>
    showDialog<Acronym>(context: context, builder: (_) => _EditAcronymDialog(entry: entry, existing: existing));

class _EditAcronymDialog extends StatefulWidget {
  const _EditAcronymDialog({required this.entry, required this.existing});
  final Acronym entry;
  final List<Acronym> existing;
  @override
  State<_EditAcronymDialog> createState() => _EditAcronymDialogState();
}

class _EditAcronymDialogState extends State<_EditAcronymDialog> {
  late final _acronym = TextEditingController(text: widget.entry.acronym);
  late final _meaning = TextEditingController(text: widget.entry.meaning);
  late final _context = TextEditingController(text: widget.entry.context);
  late String _language = widget.entry.language;
  bool _submitted = false;

  @override
  void dispose() {
    _acronym.dispose();
    _meaning.dispose();
    _context.dispose();
    super.dispose();
  }

  bool get _duplicate => widget.existing.any((e) =>
      e.id != widget.entry.id &&
      e.clusterKey == Acronym.normalize(_acronym.text) &&
      e.language == _language &&
      e.meaning.trim().toLowerCase() == _meaning.text.trim().toLowerCase());

  String? get _acronymError {
    if (!_submitted) return null;
    if (_acronym.text.trim().isEmpty) return 'Enter the acronym.';
    if (_duplicate) return 'You already saved this acronym with this meaning and language.';
    return null;
  }

  String? get _contextError => _submitted && _context.text.trim().isEmpty ? 'Say where the acronym is used, so K can tell meanings apart.' : null;

  void _save() {
    setState(() => _submitted = true);
    if (_acronymError != null || _contextError != null) return;
    Navigator.of(context).pop(widget.entry.copyWith(
      acronym: _acronym.text.trim(),
      meaning: _meaning.text.trim(),
      language: _language,
      context: _context.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = DaColors.of(context);
    void changed(_) => setState(() {});
    return DaDialog(
      title: 'Edit acronym',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DaField(label: 'Acronym', controller: _acronym, errorText: _acronymError, onChanged: changed),
        const SizedBox(height: DaSpace.s4),
        DaField(label: 'Meaning', controller: _meaning, hint: 'What it stands for', optional: true, onChanged: changed),
        const SizedBox(height: DaSpace.s4),
        Text('Language', style: DaType.fieldLabel.copyWith(color: c.textPrimary)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _language,
          items: [for (final e in acronymLanguages.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
          onChanged: (v) => setState(() => _language = v ?? _language),
        ),
        const SizedBox(height: DaSpace.s4),
        DaField(label: 'Context', controller: _context, errorText: _contextError, maxLines: 3, onChanged: changed),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save changes')),
      ],
    );
  }
}
