// Componentes visuales reutilizables en todas las pantallas.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/trip.dart';
import '../models/vehicle.dart';
import '../theme.dart';
import '../utils/format.dart';

/// Tarjeta blanca con bordes redondeados y sombra suave.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
  });
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: color == Colors.white
            ? const [
                BoxShadow(color: Color(0x0A18365E), blurRadius: 12, offset: Offset(0, 3)),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Encabezado grande de cada pestaña.
class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: AppColors.navy, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -.4)),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Título de sección con acción opcional a la derecha ("Ver todos").
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(color: AppColors.navy, fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              child: Text(action!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}

/// Campo de texto con etiqueta e ícono.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    required this.label,
    this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.validator,
    this.suffix,
    this.enabled = true,
    this.onChanged,
    this.textInputAction,
  });
  final TextEditingController? controller;
  final String label;
  final IconData? icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      enabled: enabled,
      onChanged: onChanged,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon == null ? null : Icon(icon, color: AppColors.muted, size: 20),
        suffixIcon: suffix,
      ),
    );
  }
}

/// Logo de la app.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 66});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.blue, AppColors.blueDark]),
          borderRadius: BorderRadius.circular(size * .32),
          boxShadow: const [BoxShadow(color: Color(0x33087CF5), blurRadius: 16, offset: Offset(0, 8))],
        ),
        child: Icon(Icons.route_rounded, color: Colors.white, size: size * .52),
      ),
    );
  }
}

/// Tarjeta de métrica: ícono, valor grande y texto chico.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    this.foot,
    required this.icon,
    this.color = AppColors.blue,
  });
  final String label;
  final String value;
  final String? foot;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
          const SizedBox(height: 3),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800, fontSize: 21)),
          ),
          if (foot != null) ...[
            const SizedBox(height: 3),
            Text(foot!, style: const TextStyle(color: AppColors.muted, fontSize: 10.5)),
          ],
        ],
      ),
    );
  }
}

/// Fila de detalle "etiqueta ........ valor".
class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value, this.bold = false, this.color});
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(color: bold ? AppColors.ink : AppColors.muted, fontWeight: bold ? FontWeight.w800 : FontWeight.w400)),
          ),
          Text(value,
              style: TextStyle(
                  color: color ?? AppColors.ink, fontWeight: bold ? FontWeight.w800 : FontWeight.w700, fontSize: bold ? 15 : 14)),
        ],
      ),
    );
  }
}

/// Opción de menú con ícono y flecha.
class MenuTile extends StatelessWidget {
  const MenuTile({super.key, required this.icon, required this.title, this.subtitle, required this.onTap, this.color = AppColors.blue});
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.ink)),
                if (subtitle != null)
                  Text(subtitle!, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}

/// Mensaje para listas vacías.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.message, this.action, this.onAction});
  final IconData icon;
  final String title;
  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(color: AppColors.blueSoft, shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: AppColors.blue),
          ),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 16)),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, height: 1.4)),
          if (action != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(onPressed: onAction, icon: const Icon(Icons.add_rounded), label: Text(action!)),
          ],
        ],
      ),
    );
  }
}

/// Aviso de color (información, advertencia o éxito).
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.icon, required this.text, this.color = AppColors.blue, this.title});
  final IconData icon;
  final String? title;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(title!, style: TextStyle(fontWeight: FontWeight.w800, color: color)),
                  ),
                Text(text, style: const TextStyle(color: AppColors.ink, height: 1.4, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ícono de vehículo dentro de un círculo del color de su tipo.
class VehicleAvatar extends StatelessWidget {
  const VehicleAvatar({super.key, required this.isCar, this.size = 48});
  final bool isCar;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: AppColors.softForCar(isCar), borderRadius: BorderRadius.circular(size * .32)),
      child: Icon(isCar ? Icons.directions_car_filled_rounded : Icons.two_wheeler_rounded,
          color: AppColors.forCar(isCar), size: size * .55),
    );
  }
}

/// Tarjeta de vehículo para listas.
class VehicleTile extends StatelessWidget {
  const VehicleTile({super.key, required this.vehicle, required this.costPerKm, required this.onTap});
  final Vehicle vehicle;
  final double costPerKm;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final due = vehicle.dueSoon.length;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      onTap: onTap,
      child: Row(
        children: [
          VehicleAvatar(isCar: vehicle.isCar),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vehicle.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 15)),
                const SizedBox(height: 2),
                Text(
                  [vehicle.kindLabel, if (vehicle.model.isNotEmpty) vehicle.model].join(' · '),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                if (due > 0) ...[
                  const SizedBox(height: 6),
                  StatusChip(
                    text: due == 1 ? '1 mantenimiento próximo' : '$due mantenimientos próximos',
                    color: AppColors.orange,
                    icon: Icons.build_circle_outlined,
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(money(costPerKm),
                  style: TextStyle(color: AppColors.forCar(vehicle.isCar), fontWeight: FontWeight.w800, fontSize: 18)),
              const Text('por km', style: TextStyle(color: AppColors.muted, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tarjeta de viaje para el historial.
class TripTile extends StatelessWidget {
  const TripTile({super.key, required this.trip, this.onTap});
  final TripRecord trip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isCar = !trip.usedMoto;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 10),
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          VehicleAvatar(isCar: isCar, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${trip.origin} › ${trip.destination}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
                const SizedBox(height: 3),
                Text('${decimal(trip.kilometers, 0)} km · ${shortDate(trip.date)}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(money(trip.chosenCost), style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800)),
              if (trip.savings > 0)
                Text('ahorro ${money(trip.savings)}', style: const TextStyle(color: AppColors.green, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Etiqueta chica de color.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.text, required this.color, this.icon});
  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: 4)],
          Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Barra horizontal partida en segmentos de colores (ej.: nafta vs desgaste).
class SplitBar extends StatelessWidget {
  const SplitBar({super.key, required this.parts, this.height = 12});
  final List<(double, Color)> parts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final total = parts.fold(0.0, (s, p) => s + p.$1);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (final p in parts)
              if (p.$1 > 0)
                Expanded(
                  flex: total <= 0 ? 1 : (p.$1 / total * 1000).round().clamp(1, 1000),
                  child: Container(color: p.$2),
                ),
            if (total <= 0) Expanded(child: Container(color: AppColors.line)),
          ],
        ),
      ),
    );
  }
}

/// Punto de color + texto, para leyendas de gráficos.
class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, required this.label, this.value});
  final Color color;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        if (value != null) ...[
          const SizedBox(width: 6),
          Text(value!, style: const TextStyle(color: AppColors.ink, fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }
}

/// Gráfico de anillo (donut) con un texto en el centro.
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.values, required this.center, this.caption, this.size = 150});
  final List<(double, Color)> values;
  final String center;
  final String? caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(values),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                child: Text(center, style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800, fontSize: 18)),
              ),
              if (caption != null) Text(caption!, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.values);
  final List<(double, Color)> values;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 18.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final total = values.fold(0.0, (s, v) => s + v.$1);
    final base = Paint()
      ..color = AppColors.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final v in values) {
      if (v.$1 <= 0) continue;
      final sweep = v.$1 / total * math.pi * 2;
      final paint = Paint()
        ..color = v.$2
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweep - 0.03, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.values != values;
}

/// Gráfico de barras agrupadas (auto y moto) por mes.
class MonthlyBars extends StatelessWidget {
  const MonthlyBars({super.key, required this.labels, required this.car, required this.moto, this.height = 150});
  final List<String> labels;
  final List<double> car;
  final List<double> moto;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxValue = [...car, ...moto, 1.0].reduce(math.max);
    Widget bar(double v, Color c) => Container(
          width: 11,
          height: math.max(3, v / maxValue * (height - 24)),
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(5)),
        );
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < labels.length; i++)
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [bar(car[i], AppColors.blue), const SizedBox(width: 3), bar(moto[i], AppColors.orange)],
                ),
                const SizedBox(height: 6),
                Text(labels[i], style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              ],
            ),
        ],
      ),
    );
  }
}

/// Pide confirmación antes de una acción destructiva. Devuelve true si acepta.
Future<bool> confirmAction(BuildContext context, {required String title, required String message, String confirm = 'Eliminar'}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.red, minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirm),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
