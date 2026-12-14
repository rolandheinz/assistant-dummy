// Acronyms page (sidebar): the user adds acronyms (several at once in one field)
// with a language and context, and browses everything they've provided,
// either grouped by acronym (one group = one cluster) or as a table.
// HTML: #acronyms in the click dummy.

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/acronym.dart';
import '../data/sample_data.dart';
import '../theme/da_tokens.dart';
import '../widgets/da_components.dart';
import '../widgets/da_dialogs.dart';
import '../widgets/da_shell.dart';

enum _View { grouped, table }

class AcronymsScreen extends StatelessWidget {
  const AcronymsScreen({super.key});

  @override
  Widget build(BuildContext context) => const DaShell(
        body: DaPage(maxWidth: 960, children: [
          DaPageHeader(title: 'Acronyms', caption: 'Teach K what your acronyms mean, so transcripts and recaps get them right'),
          SizedBox(height: DaSpace.s6),
          AcronymsSection(),
        ]),
      );
}

/// The list and its tools, inside one card.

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
      DaHeading(
        'Your acronyms',
        caption: all.isEmpty
            ? 'One acronym can have several meanings. Add each with its language and context.'
            : '${all.length} ${all.length == 1 ? 'entry' : 'entries'} for $clusterCount ${clusterCount == 1 ? 'acronym' : 'acronyms'}',
      ),
      Wrap(spacing: DaSpace.s2, children: [
        if (all.isNotEmpty && !sampleAcronyms.every((s) => all.any((a) => a.id == s.id)))
          FButton(variant: .ghost, mainAxisSize: .min, onPress: state.loadExampleAcronyms, child: const Text('Load examples')),
        FButton(mainAxisSize: .min, onPress: () => _add(), prefix: const Icon(Icons.add_rounded), child: const Text('Add acronyms')),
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
              FButton(variant: .outline, mainAxisSize: .min, onPress: () => _add(), prefix: const Icon(Icons.add_rounded), child: const Text('Add acronyms')),
              FButton(variant: .ghost, mainAxisSize: .min, onPress: state.loadExampleAcronyms, child: const Text('Load examples')),
            ]),
          ),
        ]),
      );
    }

    final filters = Wrap(spacing: DaSpace.s3, runSpacing: DaSpace.s3, crossAxisAlignment: WrapCrossAlignment.center, children: [
      SizedBox(
        width: 300,
        child: FTextField(
          control: .managed(controller: _search, onChange: (v) => setState(() => _query = v.text.trim())),
          hint: 'Search acronym, meaning or context',
          prefixBuilder: (context, style, variants) => const Padding(
            padding: EdgeInsets.only(left: DaSpace.s3),
            child: Icon(Icons.search_rounded, size: 18),
          ),
          clearable: (v) => v.text.isNotEmpty,
        ),
      ),
      SizedBox(
        width: 190,
        child: FSelect<String>(
          key: ValueKey(usedLanguages.join()),
          items: {
            'All languages': 'all',
            for (final e in acronymLanguages.entries)
              if (usedLanguages.contains(e.key)) e.value: e.key,
          },
          control: .managed(initial: _language, onChange: (v) => setState(() => _language = v ?? 'all')),
        ),
      ),
      SizedBox(
        width: 240,
        child: DaSegmented<_View>(
          options: const [(_View.grouped, 'Grouped', Icons.view_agenda_outlined), (_View.table, 'Table', Icons.table_rows_outlined)],
          value: _view,
          onChanged: (v) => setState(() => _view = v),
        ),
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
          _Cluster(entries: group, onAdd: () => _add(prefill: '${group.first.acronym} / '), onEdit: _edit, onDelete: _delete),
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

Widget _entryMenu(Acronym a, ValueChanged<Acronym> onEdit, ValueChanged<Acronym> onDelete) => DaMoreMenu(
      tooltip: 'More actions for ${a.acronym}',
      groups: [
        [
          (icon: Icons.edit_outlined, label: 'Edit', onPress: () => onEdit(a), destructive: false),
          (icon: Icons.delete_outline_rounded, label: 'Delete', onPress: () => onDelete(a), destructive: true),
        ],
      ],
    );

/// Language code chip with the full language name as tooltip.
Widget _languageChip(Acronym a) =>
    FTooltip(tipBuilder: (_, _) => Text(a.languageLabel), child: DaChip(_languageCode(a)));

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
    final compact = DaLayout.isCompact(context);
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
            _languageChip(a),
            _entryMenu(a, onEdit, onDelete),
          ]),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: FButton(variant: .ghost, size: .sm, mainAxisSize: .min, onPress: onAdd, prefix: const Icon(Icons.add_rounded), child: const Text('Add another meaning')),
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
                  DataCell(_languageChip(a)),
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

/// One entry of the add field, parsed. [language] is an ISO code from
/// [acronymLanguages], or null when the line has none (the dialog's default
/// applies). [unknownLanguage] holds a language the line gave that isn't known.
typedef ParsedAcronym = ({String acronym, String meaning, String? language, String? context, String? unknownLanguage});

/// Field separators within one line: "/" with spaces around it, "|" or a tab
/// (pasting from a spreadsheet). A plain "/" stays part of the text ("P/L").
final _fieldSeparator = RegExp(r'\s+/\s+|\s*\|\s*|\t');

/// Maps "de", "German", "Deutsch" … to the ISO code, or null if unknown.
String? acronymLanguageCode(String input) {
  final s = input.trim().toLowerCase();
  if (s.isEmpty) return null;
  for (final e in acronymLanguages.entries) {
    if (s == e.key || s == e.value.toLowerCase()) return e.key;
  }
  return const {
    'deutsch': 'de', 'englisch': 'en', 'français': 'fr', 'francais': 'fr', 'französisch': 'fr',
    'español': 'es', 'espanol': 'es', 'spanisch': 'es', 'italiano': 'it', 'italienisch': 'it',
  }[s];
}

/// Splits the field into entries, one per line:
///   Acronym / Meaning / Language / Context
/// Only the acronym is needed. Lines without "/", "|" or tabs keep the short
/// form: several acronyms separated by commas or semicolons, each with an
/// optional meaning after "=" or ":", e.g. "KW = Kalenderwoche, GTM".
List<ParsedAcronym> parseAcronymInput(String text) {
  final out = <ParsedAcronym>[];
  for (final line in text.split('\n')) {
    if (line.trim().isEmpty) continue;
    if (_fieldSeparator.hasMatch(line.trim())) {
      final f = line.trim().split(_fieldSeparator).map((e) => e.trim()).toList();
      if (f.first.isEmpty) continue;
      final lang = f.length > 2 && f[2].isNotEmpty ? f[2] : null;
      final code = lang == null ? null : acronymLanguageCode(lang);
      final ctx = f.length > 3 ? f.sublist(3).where((e) => e.isNotEmpty).join(' / ') : '';
      out.add((
        acronym: f[0],
        meaning: f.length > 1 ? f[1] : '',
        language: code,
        context: ctx.isEmpty ? null : ctx,
        unknownLanguage: lang != null && code == null ? lang : null,
      ));
      continue;
    }
    for (final part in line.split(RegExp(r'[,;]'))) {
      if (part.trim().isEmpty) continue;
      final m = RegExp(r'^\s*([^=:]+?)\s*(?:[=:]\s*(.*))?$').firstMatch(part)!;
      out.add((acronym: m.group(1)!.trim(), meaning: (m.group(2) ?? '').trim(), language: null, context: null, unknownLanguage: null));
    }
  }
  return out;
}

Future<AddAcronymsResult?> showAddAcronymsDialog(BuildContext context, {required List<Acronym> existing, String? prefill}) =>
    showDaDialog<AddAcronymsResult>(context, (_) => _AddAcronymsDialog(existing: existing, prefill: prefill));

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

  String _languageOf(ParsedAcronym p) => p.language ?? _language;
  String _contextOf(ParsedAcronym p) => p.context ?? _context.text.trim();

  bool _exists(ParsedAcronym p) => widget.existing.any((e) =>
      e.clusterKey == Acronym.normalize(p.acronym) && e.language == _languageOf(p) && e.meaning.toLowerCase() == p.meaning.toLowerCase());

  String? get _inputError {
    final parsed = _parsed;
    final unknown = parsed.where((p) => p.unknownLanguage != null).map((p) => '“${p.unknownLanguage}”').toSet();
    if (unknown.isNotEmpty) {
      return 'Unknown language ${unknown.join(', ')}. Use ${acronymLanguages.values.join(', ')} or its code, e.g. “de”.';
    }
    return _submitted && parsed.isEmpty ? 'Enter at least one acronym.' : null;
  }

  /// The default context is only needed for lines that don't give their own.
  bool get _needsDefaultContext => _parsed.any((p) => p.context == null);

  String? get _contextError => _submitted && _needsDefaultContext && _context.text.trim().isEmpty
      ? 'Say where these acronyms are used, so K can tell meanings apart.'
      : null;

  void _save() {
    setState(() => _submitted = true);
    if (_inputError != null || _contextError != null) return;
    final now = DateTime.now();
    final seen = <String>{};
    final added = <Acronym>[];
    var skipped = 0;
    for (final (i, p) in _parsed.indexed) {
      final key = '${Acronym.normalize(p.acronym)}|${p.meaning.toLowerCase()}|${_languageOf(p)}';
      if (_exists(p) || !seen.add(key)) {
        skipped++;
        continue;
      }
      added.add(Acronym(
        id: '${now.microsecondsSinceEpoch}-$i',
        acronym: p.acronym,
        meaning: p.meaning,
        language: _languageOf(p),
        context: _contextOf(p),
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
      wide: true,
      subtitle: 'One per line, with its meaning, language and context. What a line leaves out comes from the fields below.',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DaField(
          label: 'Acronyms',
          controller: _input,
          autofocus: true,
          minLines: 5,
          maxLines: 10,
          onChanged: changed,
          hint: 'KW / Kalenderwoche / German / Project planning\nARR / Annual recurring revenue / English / Finance reports\nGTM, OKR, QBR',
          helper: 'Acronym / Meaning / Language / Context. Only the acronym is needed. “|” or tabs work too, e.g. pasted from a spreadsheet.',
          errorText: _inputError,
        ),
        if (parsed.isNotEmpty) ...[
          const SizedBox(height: DaSpace.s3),
          Text('${parsed.length} ${parsed.length == 1 ? 'acronym' : 'acronyms'} to add', style: DaType.caption.copyWith(color: c.textMuted)),
          const SizedBox(height: DaSpace.s2),
          Container(
            decoration: BoxDecoration(border: Border.all(color: c.borderSubtle), borderRadius: DaRadius.mdAll),
            child: Column(children: [
              for (final (i, p) in parsed.indexed) _previewRow(c, p, first: i == 0),
            ]),
          ),
        ],
        const SizedBox(height: DaSpace.s4),
        FSelect<String>(
          label: const Text('Language'),
          description: const Text('For lines without a language.'),
          items: {for (final e in acronymLanguages.entries) e.value: e.key},
          control: .managed(initial: _language, onChange: (v) => setState(() => _language = v ?? _language)),
        ),
        const SizedBox(height: DaSpace.s4),
        DaField(
          label: 'Context',
          controller: _context,
          hint: 'Where they’re used, e.g. “Project planning and status meetings”',
          helper: 'For lines without a context.',
          optional: !_needsDefaultContext,
          errorText: _contextError,
          maxLines: 3,
          onChanged: changed,
        ),
      ]),
      actions: [
        FButton(variant: .ghost, mainAxisSize: .min, onPress: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FButton(mainAxisSize: .min, onPress: _save, child: Text(parsed.length > 1 ? 'Add ${parsed.length} acronyms' : 'Add acronym')),
      ],
    );
  }

  /// One parsed entry: acronym, meaning, language and context as they'll be saved.
  Widget _previewRow(DaColors c, ParsedAcronym p, {required bool first}) {
    final exists = _exists(p);
    final ctx = _contextOf(p);
    final muted = DaType.caption.copyWith(color: c.textMuted);
    final chip = exists
        ? const DaChip('Already saved', tone: DaChipTone.dashed)
        : p.unknownLanguage != null
            ? DaChip(p.unknownLanguage!, tone: DaChipTone.error, icon: Icons.error_outline_rounded)
            : DaChip(acronymLanguages[_languageOf(p)] ?? _languageOf(p));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: DaSpace.s3, vertical: DaSpace.s2),
      decoration: BoxDecoration(border: first ? null : Border(top: BorderSide(color: c.borderSubtle))),
      // Narrow (phone): the chip goes under the meaning, so long words don't break.
      child: LayoutBuilder(builder: (context, box) {
        final narrow = box.maxWidth < 440;
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: narrow ? 64 : 72,
            child: Text(p.acronym, style: DaType.bodyStrong.copyWith(color: exists ? c.textMuted : c.textPrimary), overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: DaSpace.s2),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.meaning.isEmpty ? 'No meaning given' : p.meaning,
                  style: DaType.caption.copyWith(fontSize: 14, color: p.meaning.isEmpty || exists ? c.textMuted : c.textPrimary)),
              Text(ctx.isEmpty ? 'No context yet' : ctx, style: muted, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (narrow) ...[const SizedBox(height: 4), chip],
            ]),
          ),
          if (!narrow) ...[const SizedBox(width: DaSpace.s2), chip],
        ]);
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// Edit dialog: one entry
// ---------------------------------------------------------------------------

Future<Acronym?> showEditAcronymDialog(BuildContext context, {required Acronym entry, required List<Acronym> existing}) =>
    showDaDialog<Acronym>(context, (_) => _EditAcronymDialog(entry: entry, existing: existing));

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
    void changed(_) => setState(() {});
    return DaDialog(
      title: 'Edit acronym',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DaField(label: 'Acronym', controller: _acronym, errorText: _acronymError, onChanged: changed),
        const SizedBox(height: DaSpace.s4),
        DaField(label: 'Meaning', controller: _meaning, hint: 'What it stands for', optional: true, onChanged: changed),
        const SizedBox(height: DaSpace.s4),
        FSelect<String>(
          label: const Text('Language'),
          items: {for (final e in acronymLanguages.entries) e.value: e.key},
          control: .managed(initial: _language, onChange: (v) => setState(() => _language = v ?? _language)),
        ),
        const SizedBox(height: DaSpace.s4),
        DaField(label: 'Context', controller: _context, errorText: _contextError, maxLines: 3, onChanged: changed),
      ]),
      actions: [
        FButton(variant: .ghost, mainAxisSize: .min, onPress: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FButton(mainAxisSize: .min, onPress: _save, child: const Text('Save changes')),
      ],
    );
  }
}
