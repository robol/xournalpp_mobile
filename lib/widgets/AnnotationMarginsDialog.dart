import 'package:material_ui/material_ui.dart';
import 'package:xournalpp/generated/l10n.dart';
import 'package:xournalpp/src/AnnotationMargins.dart';

class AnnotationMarginsDialog extends StatefulWidget {
  const AnnotationMarginsDialog({super.key, this.hasPdf = false});

  final bool hasPdf;

  @override
  State<AnnotationMarginsDialog> createState() =>
      _AnnotationMarginsDialogState();
}

class _AnnotationMarginsDialogState extends State<AnnotationMarginsDialog> {
  final _width = TextEditingController(text: '50');
  var _unit = AnnotationMarginUnit.percent;
  var _savePdf = false;

  AnnotationMarginOptions get _options => AnnotationMarginOptions(
    amount:
        double.tryParse(_width.text.trim().replaceAll(',', '.')) ?? double.nan,
    unit: _unit,
    saveBackgroundSeparately: _savePdf,
  );

  @override
  void dispose() {
    _width.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return AlertDialog(
      title: Text(s.annotationMarginsTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.annotationMarginsDescription),
            const SizedBox(height: 16),
            DropdownButton<AnnotationMarginUnit>(
              value: _unit,
              isExpanded: true,
              items: [
                DropdownMenuItem(
                  value: AnnotationMarginUnit.percent,
                  child: Text(s.annotationMarginsPercent),
                ),
                DropdownMenuItem(
                  value: AnnotationMarginUnit.millimeters,
                  child: Text(s.annotationMarginsMillimeters),
                ),
              ],
              onChanged: (unit) {
                if (unit == null || unit == _unit) return;
                setState(() {
                  _unit = unit;
                  _width.text = unit == AnnotationMarginUnit.percent
                      ? '50'
                      : '100';
                });
              },
            ),
            TextField(
              controller: _width,
              decoration: InputDecoration(
                labelText: s.annotationMarginsWidth,
                suffixText: _unit == AnnotationMarginUnit.percent ? '%' : 'mm',
                errorText: _options.isValid
                    ? null
                    : s.annotationMarginsInvalidWidth,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (widget.hasPdf)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.annotationMarginsSaveBackground),
                value: _savePdf,
                onChanged: (value) => setState(() => _savePdf = value ?? false),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        TextButton(
          onPressed: !_options.isValid
              ? null
              : () => Navigator.pop(context, _options),
          child: Text(s.annotationMarginsCreate),
        ),
      ],
    );
  }
}
