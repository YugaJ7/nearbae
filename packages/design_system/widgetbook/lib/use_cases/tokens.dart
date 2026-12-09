import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:nearbae_widgetbook/use_cases/common.dart';
import 'package:widgetbook/widgetbook.dart';

List<WidgetbookComponent> tokenComponents() => [
  component('Colors', [useCase('All colour tokens', _colors)]),
  component('Typography', [useCase('Type scale', _typography)]),
  component('Spacing', [useCase('Spacing scale', _spacing)]),
  component('Radius', [useCase('Radii', _radius)]),
  component('Motion', [useCase('Durations', _motion)]),
];

Widget _colors(BuildContext context) {
  final c = context.nbColors;
  final t = context.nbText;
  return Wrap(
    spacing: NbSpacing.md,
    runSpacing: NbSpacing.md,
    children: [
      for (final (name, color) in [
        ('bg/canvas', c.bgCanvas),
        ('bg/surface', c.bgSurface),
        ('bg/raised', c.bgRaised),
        ('bg/selected', c.bgSelected),
        ('bg/inverse', c.bgInverse),
        ('bg/accent', c.bgAccent),
        ('bg/warning', c.bgWarning),
        ('text/primary', c.textPrimary),
        ('text/secondary', c.textSecondary),
        ('text/muted', c.textMuted),
        ('text/on-inverse', c.textOnInverse),
        ('text/accent', c.textAccent),
        ('text/warning', c.textWarning),
        ('text/success', c.textSuccess),
        ('text/danger', c.textDanger),
        ('border/default', c.borderDefault),
        ('border/strong', c.borderStrong),
        ('border/selected', c.borderSelected),
        ('border/accent', c.borderAccent),
        ('border/warning', c.borderWarning),
        ('border/danger', c.borderDanger),
        ('border/success', c.borderSuccess),
        ('icon/primary', c.iconPrimary),
        ('icon/muted', c.iconMuted),
        ('brand/blue', c.brandBlue),
        ('brand/teal', c.brandTeal),
        ('illustration/coral', c.illustrationCoral),
        ('illustration/ink', c.illustrationInk),
        ('illustration/paper', c.illustrationPaper),
      ])
        SizedBox(
          width: 140,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: NbRadius.all(NbRadius.sm),
                  border: Border.all(color: c.borderDefault),
                ),
              ),
              const SizedBox(height: NbSpacing.xs),
              Text(name, style: t.captionSmall.copyWith(color: c.textPrimary)),
              Text(
                _hex(color),
                style: t.monoOverline.copyWith(color: c.textMuted),
              ),
            ],
          ),
        ),
    ],
  );
}

Widget _typography(BuildContext context) {
  final c = context.nbColors;
  final t = context.nbText;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (name, style) in [
        ('display/hero', t.displayHero),
        ('display/screen', t.displayScreen),
        ('title/large', t.titleLarge),
        ('heading/section', t.headingSection),
        ('heading/list', t.headingList),
        ('body/default', t.bodyDefault),
        ('body/strong', t.bodyStrong),
        ('label/default', t.labelDefault),
        ('label/compact', t.labelCompact),
        ('caption/default', t.captionDefault),
        ('caption/small', t.captionSmall),
        ('mono/overline', t.monoOverline),
        ('mono/number', t.monoNumber),
      ])
        Labelled(
          label: name,
          child: Text(
            name == 'mono/number' ? '₹240' : 'Pool your order',
            style: style.copyWith(color: c.textPrimary),
          ),
        ),
    ],
  );
}

Widget _spacing(BuildContext context) {
  final c = context.nbColors;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (name, value) in const [
        ('xxs', NbSpacing.xxs),
        ('xs', NbSpacing.xs),
        ('sm', NbSpacing.sm),
        ('md', NbSpacing.md),
        ('lg', NbSpacing.lg),
        ('xl', NbSpacing.xl),
        ('xxl', NbSpacing.xxl),
      ])
        Labelled(
          label: '$name · ${value.toInt()}',
          child: Container(
            width: value,
            height: NbSpacing.lg,
            color: c.bgAccent,
          ),
        ),
    ],
  );
}

Widget _radius(BuildContext context) {
  final c = context.nbColors;
  return Wrap(
    spacing: NbSpacing.lg,
    runSpacing: NbSpacing.lg,
    children: [
      for (final (name, value) in const [
        ('xs', NbRadius.xs),
        ('sm', NbRadius.sm),
        ('control', NbRadius.control),
        ('md', NbRadius.md),
        ('lg', NbRadius.lg),
        ('xl', NbRadius.xl),
        ('2xl', NbRadius.xxl),
        ('full', NbRadius.full),
      ])
        Labelled(
          label: '$name · ${value.toInt()}',
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: c.bgSelected,
              borderRadius: NbRadius.all(value),
              border: Border.all(color: c.borderStrong),
            ),
          ),
        ),
    ],
  );
}

Widget _motion(BuildContext context) {
  final c = context.nbColors;
  final t = context.nbText;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (name, value) in const [
        ('motion/fast', NbMotion.fast),
        ('motion/medium', NbMotion.medium),
        ('motion/slow', NbMotion.slow),
        ('motion/radar', NbMotion.radar),
        ('motion/stagger (per item)', NbMotion.staggerStep),
      ])
        Labelled(
          label: name,
          child: Text(
            '${value.inMilliseconds} ms',
            style: t.bodyDefault.copyWith(color: c.textPrimary),
          ),
        ),
    ],
  );
}

String _hex(Color color) {
  final rgb = color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
  return '#${rgb.toUpperCase()}';
}
