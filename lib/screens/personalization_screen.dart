import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/fitness_profile.dart';
import '../state/app_state.dart';

const _shapeLabels = ['Muscular', 'Ideal', 'Normal', 'Fat', 'Obese'];
const _holdLabels = ['<20s', '20-60s', '>60s'];
const _repLabels = ['<20', '20-60', '>60'];
const _focusOptions = ['Full Body', 'Shoulders', 'Chest', 'Arms', 'Back', 'Stomach', 'Legs'];
const _goalOptions = [
  ('🏋️', 'Weight Loss'),
  ('😴', 'Better Sleep Quality'),
  ('🧘', 'Body Relaxation'),
  ('🍏', 'Improve Health'),
  ('😮‍💨', 'Relieve Stress'),
];
const _experienceOptions = [
  ('Beginner', "I'm new to working out"),
  ('Intermediate', 'I work out regularly'),
  ('Expert', 'I am experienced'),
];
const _dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

class PersonalizationScreen extends StatefulWidget {
  const PersonalizationScreen({super.key});

  @override
  State<PersonalizationScreen> createState() => _PersonalizationScreenState();
}

class _PersonalizationScreenState extends State<PersonalizationScreen> {
  final _pc = PageController();
  final _nameCtrl = TextEditingController();
  int _page = 0;
  bool _finishing = false;
  late FitnessProfile _p;
  static const _steps = 15;

  @override
  void initState() {
    super.initState();
    final existing = context.read<AppState>().profile;
    _p = existing ?? const FitnessProfile();
    _nameCtrl.text = _p.name.isNotEmpty ? _p.name : (context.read<AppState>().user?.name ?? '');
  }

  @override
  void dispose() {
    _pc.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _set(FitnessProfile next) => setState(() => _p = next);

  void _next() {
    if (_page >= _steps - 1) {
      _finish();
    } else {
      _pc.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeInOut);
    }
  }

  void _back() {
    if (_page > 0) {
      _pc.previousPage(duration: const Duration(milliseconds: 280), curve: Curves.easeInOut);
    }
  }

  Future<void> _finish() async {
    setState(() => _finishing = true);
    _p = _p.copyWith(name: _nameCtrl.text.trim(), completed: true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    await context.read<AppState>().saveProfile(_p);
    // AppState gate swaps this screen out for the main app automatically.
  }

  @override
  Widget build(BuildContext context) {
    if (_finishing) return const _BuildingPlan();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _page > 0 ? _back : null,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: (_page + 1) / _steps, minHeight: 6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${_page + 1}/$_steps', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pc,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _steps,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: _buildStep(i),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _next,
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
                      child: const Text('Skip'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _next,
                      style: FilledButton.styleFrom(padding: const EdgeInsets.all(14)),
                      child: Text(_page == _steps - 1 ? 'Finish' : 'Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(int i) {
    switch (i) {
      case 0:
        return _Q(
          'Select Your Gender',
          "Let's start by understanding you.",
          Row(
            children: [
              _BigChoice(
                icon: Icons.man,
                label: 'Man',
                selected: _p.gender == 'Man',
                onTap: () => _set(_p.copyWith(gender: 'Man')),
              ),
              const SizedBox(width: 16),
              _BigChoice(
                icon: Icons.woman,
                label: 'Woman',
                selected: _p.gender == 'Woman',
                onTap: () => _set(_p.copyWith(gender: 'Woman')),
              ),
            ],
          ),
        );
      case 1:
        return _Q(
          "What's Your Focus Area?",
          'Where would you like to channel your energy?',
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _focusOptions.map((o) {
              final sel = _p.focusAreas.contains(o);
              return FilterChip(
                label: Text(o),
                selected: sel,
                onSelected: (_) {
                  final list = [..._p.focusAreas];
                  sel ? list.remove(o) : list.add(o);
                  _set(_p.copyWith(focusAreas: list));
                },
              );
            }).toList(),
          ),
        );
      case 2:
        return _Q(
          "What's Your Fitness Goal?",
          'Tell us what you aim to achieve.',
          Column(
            children: _goalOptions.map((g) {
              return _OptionTile(
                leading: Text(g.$1, style: const TextStyle(fontSize: 26)),
                title: g.$2,
                selected: _p.goal == g.$2,
                onTap: () => _set(_p.copyWith(goal: g.$2)),
              );
            }).toList(),
          ),
        );
      case 3:
        return _Q(
          'Your Current Body Shape',
          'Help us understand your starting point.',
          _LabeledSlider(
            labels: _shapeLabels,
            value: _p.currentShape,
            onChanged: (v) => _set(_p.copyWith(currentShape: v)),
          ),
        );
      case 4:
        return _Q(
          'Your Desired Body Shape',
          "What's your ideal aspiration?",
          _LabeledSlider(
            labels: _shapeLabels,
            value: _p.desiredShape,
            onChanged: (v) => _set(_p.copyWith(desiredShape: v)),
          ),
        );
      case 5:
        return _Q(
          'Have You Worked Out Before?',
          'Share your fitness background.',
          Column(
            children: _experienceOptions.map((e) {
              return _OptionTile(
                leading: const Icon(Icons.bar_chart, size: 26),
                title: e.$1,
                subtitle: e.$2,
                selected: _p.experience == e.$1,
                onTap: () => _set(_p.copyWith(experience: e.$1)),
              );
            }).toList(),
          ),
        );
      case 6:
        return _Q(
          'Do You Live a Sedentary Lifestyle?',
          'Tell us about your daily routine.',
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _YesNo(label: 'No', selected: !_p.sedentary, onTap: () => _set(_p.copyWith(sedentary: false))),
              const SizedBox(width: 24),
              _YesNo(label: 'Yes', selected: _p.sedentary, onTap: () => _set(_p.copyWith(sedentary: true))),
            ],
          ),
        );
      case 7:
        return _Q(
          'How Long Can You Hold a Plank?',
          'Show us your core endurance.',
          _LabeledSlider(
            labels: _holdLabels,
            value: _p.plankHold,
            onChanged: (v) => _set(_p.copyWith(plankHold: v)),
          ),
        );
      case 8:
        return _Q(
          'How Many Leg Raises Can You Do?',
          "Let's gauge your lower-body strength.",
          _LabeledSlider(
            labels: _repLabels,
            value: _p.legRaises,
            onChanged: (v) => _set(_p.copyWith(legRaises: v)),
          ),
        );
      case 9:
        return _Q(
          "What's Your Name?",
          "We'd love to know your name.",
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Your name',
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        );
      case 10:
        return _Q(
          'How Old Are You?',
          'Share your date of birth.',
          _DatePickerField(
            dobIso: _p.dobIso,
            onPicked: (iso) => _set(_p.copyWith(dobIso: iso)),
          ),
        );
      case 11:
        return _Q(
          "What's Your Height?",
          'Scroll to your height in centimetres.',
          _Wheel(
            min: 120,
            max: 220,
            value: _p.heightCm,
            unit: 'cm',
            onChanged: (v) => _set(_p.copyWith(heightCm: v)),
          ),
        );
      case 12:
        return _Q(
          'Your Current Weight',
          'Share your current weight.',
          _Wheel(
            min: 30,
            max: 200,
            value: _p.weightKg.round(),
            unit: 'kg',
            onChanged: (v) => _set(_p.copyWith(weightKg: v.toDouble())),
          ),
        );
      case 13:
        return _Q(
          'Your Target Weight',
          'Where would you like to be?',
          _Wheel(
            min: 30,
            max: 200,
            value: _p.targetWeightKg.round(),
            unit: 'kg',
            onChanged: (v) => _set(_p.copyWith(targetWeightKg: v.toDouble())),
          ),
        );
      case 14:
        return _Q(
          'Set Your Weekly Workout Plan',
          'How often can you work out each week?',
          Column(
            children: [
              Text('${_p.workoutDays.length}',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.bold)),
              Text('days / week', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: List.generate(7, (d) {
                  final sel = _p.workoutDays.contains(d);
                  return ChoiceChip(
                    label: Text(_dayNames[d]),
                    selected: sel,
                    onSelected: (_) {
                      final list = [..._p.workoutDays];
                      sel ? list.remove(d) : list.add(d);
                      list.sort();
                      _set(_p.copyWith(workoutDays: list));
                    },
                  );
                }),
              ),
            ],
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

// ---- shared pieces ----

class _Q extends StatelessWidget {
  const _Q(this.title, this.subtitle, this.child);
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(title, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(subtitle, style: text.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 28),
        child,
      ],
    );
  }
}

class _BigChoice extends StatelessWidget {
  const _BigChoice({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 28),
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? cs.primary : Colors.transparent, width: 2),
          ),
          child: Column(
            children: [
              Icon(icon, size: 64, color: selected ? cs.primary : cs.onSurfaceVariant),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.selected,
    required this.onTap,
    this.leading,
    this.subtitle,
  });
  final String title;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? cs.primary : Colors.transparent, width: 2),
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    if (subtitle != null)
                      Text(subtitle!, style: TextStyle(color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: cs.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _YesNo extends StatelessWidget {
  const _YesNo({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 110,
        height: 110,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? cs.primary : cs.surfaceContainerHighest,
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: selected ? cs.onPrimary : cs.onSurface,
            )),
      ),
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  const _LabeledSlider({required this.labels, required this.value, required this.onChanged});
  final List<String> labels;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(labels[value.clamp(0, labels.length - 1)],
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                )),
        const SizedBox(height: 16),
        Slider(
          value: value.toDouble(),
          min: 0,
          max: (labels.length - 1).toDouble(),
          divisions: labels.length - 1,
          onChanged: (v) => onChanged(v.round()),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [for (final l in labels) Text(l, style: const TextStyle(fontSize: 12))],
        ),
      ],
    );
  }
}

class _Wheel extends StatefulWidget {
  const _Wheel({required this.min, required this.max, required this.value, required this.unit, required this.onChanged});
  final int min;
  final int max;
  final int value;
  final String unit;
  final ValueChanged<int> onChanged;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final FixedExtentScrollController _controller;
  late int _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.value;
    _controller = FixedExtentScrollController(
      initialItem: (widget.value - widget.min).clamp(0, widget.max - widget.min),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: cs.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: 48,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (i) {
              setState(() => _selected = widget.min + i);
              widget.onChanged(widget.min + i);
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.max - widget.min + 1,
              builder: (context, i) {
                final v = widget.min + i;
                final selected = v == _selected;
                return Center(
                  child: Text(
                    '$v ${widget.unit}',
                    style: TextStyle(
                      fontSize: selected ? 24 : 18,
                      fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      color: selected ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({required this.dobIso, required this.onPicked});
  final String dobIso;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final label = dobIso.isEmpty ? 'Select your date of birth' : dobIso;
    return OutlinedButton.icon(
      onPressed: () async {
        final now = DateTime.now();
        final initial = dobIso.isNotEmpty ? DateTime.tryParse(dobIso) ?? DateTime(2000) : DateTime(2000);
        final picked = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: DateTime(1940),
          lastDate: now,
        );
        if (picked != null) {
          onPicked('${picked.year.toString().padLeft(4, '0')}-'
              '${picked.month.toString().padLeft(2, '0')}-'
              '${picked.day.toString().padLeft(2, '0')}');
        }
      },
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(18)),
      icon: const Icon(Icons.calendar_today),
      label: Text(label),
    );
  }
}

class _BuildingPlan extends StatelessWidget {
  const _BuildingPlan();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text('Profile created!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Building your personalized plan…'),
          ],
        ),
      ),
    );
  }
}
