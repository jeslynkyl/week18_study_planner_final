import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';

/// Opens a dialog for creating a new subject with any name and any color.
/// Returns the new [Subject], or null if the user cancelled.
Future<Subject?> showAddSubjectDialog(BuildContext context) {
  return showDialog<Subject>(
    context: context,
    builder: (_) => const _AddSubjectDialog(),
  );
}

class _AddSubjectDialog extends StatefulWidget {
  const _AddSubjectDialog();

  @override
  State<_AddSubjectDialog> createState() => _AddSubjectDialogState();
}

class _AddSubjectDialogState extends State<_AddSubjectDialog> {
  static const _maxNameLength = 50;

  // Fixed saturation keeps every custom color soft enough that dark text on top of it stays readable.
  static const _saturation = 0.55;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  double _hue = 270;
  double _light = 0.75;
  int? _preset;

  @override
  void initState() {
    super.initState();
    _applyPreset(0, notify: false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  SubjectColors get _colors {
    final i = _preset;
    if (i != null) return SubjectColors.palette[i];
    return SubjectColors(
      HSLColor.fromAHSL(1, _hue, _saturation, _light).toColor(),
      // Same hue but very dark, so the label is always easy to read.
      HSLColor.fromAHSL(1, _hue, 0.65, 0.2).toColor(),
    );
  }

  void _applyPreset(int i, {bool notify = true}) {
    final hsl = HSLColor.fromColor(SubjectColors.palette[i].color);
    void apply() {
      _preset = i;
      _hue = hsl.hue;
      _light = hsl.lightness.clamp(0.55, 0.9).toDouble();
    }

    if (notify) {
      setState(apply);
    } else {
      apply();
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final subject = context.read<TaskProvider>().addSubject(
      name: _nameController.text,
      colors: _colors,
    );
    Navigator.pop(context, subject);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final colors = _colors;

    return AlertDialog(
      title: const Text('New subject'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                maxLength: _maxNameLength,
                decoration: const InputDecoration(
                  hintText: 'e.g. Understanding the Self',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Please enter a subject name.';
                  if (text.length < 2) {
                    return 'Name must be at least 2 characters.';
                  }
                  if (context.read<TaskProvider>().subjectExists(text)) {
                    return 'That subject already exists.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Text('Tag color', style: t.titleMedium),
              const SizedBox(height: 8),
              ListenableBuilder(
                listenable: _nameController,
                builder: (context, _) {
                  final name = _nameController.text.trim();
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      name.isEmpty ? 'Preview' : name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: colors.textColor),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              // Quick picks.
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (var i = 0; i < SubjectColors.palette.length; i++)
                    _Swatch(
                      colors: SubjectColors.palette[i],
                      selected: _preset == i,
                      onTap: () => _applyPreset(i),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Or mix your own', style: t.bodySmall),
              // Slider 1: pick the color itself from the rainbow.
              _GradientSlider(
                value: _hue,
                min: 0,
                max: 360,
                thumbColor: colors.color,
                gradient: [
                  for (var h = 0; h <= 360; h += 30)
                    HSLColor.fromAHSL(
                      1,
                      h.toDouble(),
                      _saturation,
                      0.7,
                    ).toColor(),
                ],
                onChanged: (v) => setState(() {
                  _preset = null; // leaving the presets: use the sliders
                  _hue = v;
                }),
              ),
              _GradientSlider(
                value: _light,
                min: 0.55,
                max: 0.9,
                thumbColor: colors.color,
                gradient: [
                  HSLColor.fromAHSL(1, _hue, _saturation, 0.55).toColor(),
                  HSLColor.fromAHSL(1, _hue, _saturation, 0.9).toColor(),
                ],
                onChanged: (v) => setState(() {
                  _preset = null;
                  _light = v;
                }),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(backgroundColor: AppColors.forest),
          child: const Text('Add subject'),
        ),
      ],
    );
  }
}

/// A slider whose track shows a color gradient instead of a plain line.
class _GradientSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final List<Color> gradient;
  final Color thumbColor;
  final ValueChanged<double> onChanged;

  const _GradientSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.gradient,
    required this.thumbColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(colors: gradient),
              ),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 12,
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
              thumbColor: thumbColor,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 12,
                elevation: 2,
              ),
            ),
            child: Slider(
              value: value.clamp(min, max).toDouble(),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

// A round quick-pick color; shows a check mark when selected.
class _Swatch extends StatelessWidget {
  final SubjectColors colors;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({
    required this.colors,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Tag color',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: colors.color,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(color: colors.textColor, width: 3)
                : null,
          ),
          child: selected
              ? Icon(Icons.check, size: 18, color: colors.textColor)
              : null,
        ),
      ),
    );
  }
}
