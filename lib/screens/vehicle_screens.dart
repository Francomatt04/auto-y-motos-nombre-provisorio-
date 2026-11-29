// Pantallas de vehículos: lista (10), detalle Mi Auto / Mi Moto (14 y 20)
// y alta / edición de vehículo (21).

import 'package:flutter/material.dart';

import '../models/vehicle.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// 10 · Mis vehículos.
class VehiclesTab extends StatelessWidget {
  const VehiclesTab({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          PageHeading(
            title: 'Mis vehículos',
            subtitle: 'Costo real por km: nafta + desgaste',
            trailing: IconButton.filled(
              onPressed: () => openVehicleForm(context, store),
              icon: const Icon(Icons.add_rounded),
              tooltip: 'Agregar vehículo',
            ),
          ),
          const SizedBox(height: 18),
          if (store.vehicles.isEmpty)
            EmptyState(
              icon: Icons.garage_outlined,
              title: 'Todavía no cargaste vehículos',
              message: 'Agregá tu auto y tu moto con su consumo y mantenimiento para calcular el costo real de cada viaje.',
              action: 'Agregar vehículo',
              onAction: () => openVehicleForm(context, store),
            ),
          for (final v in store.vehicles)
            VehicleTile(
              vehicle: v,
              costPerKm: v.realCostPerKm(store.priceForVehicle(v)),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => VehicleDetailScreen(store: store, vehicleId: v.id)),
              ),
            ),
          if (store.vehicles.isNotEmpty) ...[
            const SizedBox(height: 6),
            const InfoBanner(
              icon: Icons.info_outline_rounded,
              text: 'Los costos fijos (seguro, patente, cochera) no se suman a los viajes: se pagan igual aunque no uses el vehículo.',
            ),
          ],
        ],
      ),
    );
  }
}

void openVehicleForm(BuildContext context, AppStore store, {Vehicle? vehicle, VehicleKind? kind}) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => VehicleFormScreen(store: store, vehicle: vehicle, initialKind: kind)),
  );
}

/// 14 · Mi Auto / 20 · Mi Moto: costo por km y mantenimiento.
class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen({super.key, required this.store, required this.vehicleId});
  final AppStore store;
  final String vehicleId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final v = store.vehicleById(vehicleId);
        if (v == null) {
          return Scaffold(appBar: AppBar(), body: const Center(child: Text('El vehículo fue eliminado.')));
        }
        final price = store.priceForVehicle(v);
        final fuel = v.fuelPerKm(price);
        final wear = v.wearPerKm;
        final color = AppColors.forCar(v.isCar);
        final items = [...v.maintenance]..sort((a, b) => a.remainingKm(v.odometer).compareTo(b.remainingKm(v.odometer)));
        return Scaffold(
          appBar: AppBar(
            title: Text(v.isCar ? 'Mi auto' : 'Mi moto'),
            actions: [
              IconButton(
                tooltip: 'Editar',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => openVehicleForm(context, store, vehicle: v),
              ),
              IconButton(
                tooltip: 'Eliminar',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () async {
                  final ok = await confirmAction(context,
                      title: 'Eliminar ${v.name}', message: 'Se borra el vehículo y su mantenimiento. Los viajes guardados se mantienen.');
                  if (!ok || !context.mounted) return;
                  await store.deleteVehicle(v);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
            children: [
              // Tarjeta principal con el costo real por km.
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: v.isCar
                        ? const [AppColors.blue, AppColors.blueDark]
                        : const [Color(0xFFFFA63D), Color(0xFFF07F00)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(v.icon, color: Colors.white, size: 30),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(v.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                              Text([v.model, v.plate].where((s) => s.isNotEmpty).join(' · '),
                                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text('Costo real por kilómetro', style: TextStyle(color: Colors.white70)),
                    Text(money(fuel + wear),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 40, letterSpacing: -1)),
                    const SizedBox(height: 4),
                    Text(
                      'Si solo contaras la nafta creerías que es ${money(fuel)}/km',
                      style: const TextStyle(color: Colors.white, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('¿De qué se compone?', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
                    const SizedBox(height: 12),
                    SplitBar(parts: [(fuel, color), (wear, AppColors.purple)]),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 6,
                      children: [
                        LegendDot(color: color, label: 'Combustible', value: '${money(fuel)}/km'),
                        LegendDot(color: AppColors.purple, label: 'Desgaste', value: '${money(wear)}/km'),
                      ],
                    ),
                    const Divider(height: 24),
                    DetailRow(label: 'Consumo', value: '${decimal(v.consumption)} L/100 km'),
                    DetailRow(label: v.fuelType.label, value: '${money(price)}/L'),
                    DetailRow(label: 'Kilometraje', value: kilometers(v.odometer)),
                    if (v.fixedMonthly > 0)
                      DetailRow(label: 'Costos fijos (no por viaje)', value: '${money(v.fixedMonthly)}/mes'),
                  ],
                ),
              ),
              SectionTitle(
                title: 'Mantenimiento',
                action: 'Agregar ítem',
                onAction: () async {
                  final item = await editMaintenanceItem(context, null, v.odometer);
                  if (item != null) await store.saveVehicle(v.copyWith(maintenance: [...v.maintenance, item]));
                },
              ),
              if (v.dueSoon.isNotEmpty) ...[
                InfoBanner(
                  icon: Icons.build_circle_outlined,
                  color: AppColors.orange,
                  title: 'Mantenimiento próximo',
                  text: v.dueSoon.map((m) => m.name).join(', '),
                ),
                const SizedBox(height: 10),
              ],
              for (final item in items) _MaintenanceTile(store: store, vehicle: v, item: item),
              const SizedBox(height: 6),
              const Text(
                'Tocá un ítem para registrar que lo hiciste o para editar su costo y vida útil.',
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MaintenanceTile extends StatelessWidget {
  const _MaintenanceTile({required this.store, required this.vehicle, required this.item});
  final AppStore store;
  final Vehicle vehicle;
  final MaintenanceItem item;

  @override
  Widget build(BuildContext context) {
    final remaining = item.remainingKm(vehicle.odometer);
    final used = item.usedFraction(vehicle.odometer);
    final color = remaining < 0
        ? AppColors.red
        : remaining < 1000
            ? AppColors.orange
            : AppColors.green;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      onTap: () => _showActions(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink))),
              Text('${money(item.costPerKm)}/km', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.purple)),
            ],
          ),
          const SizedBox(height: 4),
          Text('${money(item.cost)} cada ${kilometers(item.lifeKm)}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: used, minHeight: 6, color: color, backgroundColor: AppColors.line),
          ),
          const SizedBox(height: 5),
          Text(
            remaining < 0 ? 'Vencido hace ${kilometers(-remaining)}' : 'Faltan ${kilometers(remaining)}',
            style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  void _showActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.check_circle_outline_rounded, color: AppColors.green),
              title: const Text('Registrar que lo hice'),
              subtitle: const Text('Reinicia el contador con el kilometraje actual'),
              onTap: () async {
                Navigator.pop(sheet);
                final km = await askOdometer(context, vehicle.odometer);
                if (km != null) {
                  await store.registerService(vehicle, item, km);
                  if (context.mounted) showMessage(context, '${item.name} registrado a los ${kilometers(km)}.');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: AppColors.blue),
              title: const Text('Editar costo y vida útil'),
              onTap: () async {
                Navigator.pop(sheet);
                final edited = await editMaintenanceItem(context, item, vehicle.odometer);
                if (edited != null) {
                  await store.saveVehicle(vehicle.copyWith(
                    maintenance: vehicle.maintenance.map((m) => m.id == item.id ? edited : m).toList(),
                  ));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
              title: const Text('Quitar ítem'),
              onTap: () async {
                Navigator.pop(sheet);
                await store.saveVehicle(vehicle.copyWith(
                  maintenance: vehicle.maintenance.where((m) => m.id != item.id).toList(),
                ));
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Diálogo para pedir el kilometraje actual.
Future<int?> askOdometer(BuildContext context, int current) {
  final controller = TextEditingController(text: current.toString());
  return showDialog<int>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('¿A qué kilometraje lo hiciste?'),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: const InputDecoration(suffixText: 'km'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(context, parseNumber(controller.text).round()),
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
}

/// Diálogo para crear o editar un ítem de mantenimiento.
Future<MaintenanceItem?> editMaintenanceItem(BuildContext context, MaintenanceItem? item, int odometer) {
  final name = TextEditingController(text: item?.name ?? '');
  final cost = TextEditingController(text: item == null ? '' : item.cost.round().toString());
  final life = TextEditingController(text: item == null ? '' : item.lifeKm.toString());
  final formKey = GlobalKey<FormState>();
  return showDialog<MaintenanceItem>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(item == null ? 'Nuevo ítem' : 'Editar ítem'),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(controller: name, label: 'Nombre (ej.: Cubiertas)', validator: requiredValidator),
            const SizedBox(height: 10),
            AppTextField(
              controller: cost,
              label: 'Costo en \$',
              keyboardType: TextInputType.number,
              validator: positiveValidator('Ingresá un costo'),
            ),
            const SizedBox(height: 10),
            AppTextField(
              controller: life,
              label: 'Vida útil en km',
              keyboardType: TextInputType.number,
              validator: positiveValidator('Ingresá los km'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () {
            if (!(formKey.currentState?.validate() ?? false)) return;
            Navigator.pop(
              context,
              MaintenanceItem(
                id: item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
                name: name.text.trim(),
                cost: parseNumber(cost.text),
                lifeKm: parseNumber(life.text).round(),
                lastDoneKm: item?.lastDoneKm ?? odometer,
              ),
            );
          },
          child: const Text('Guardar'),
        ),
      ],
    ),
  );
}

/// 21 · Agregar / editar vehículo.
class VehicleFormScreen extends StatefulWidget {
  const VehicleFormScreen({super.key, required this.store, this.vehicle, this.initialKind});
  final AppStore store;
  final Vehicle? vehicle;
  final VehicleKind? initialKind;

  @override
  State<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends State<VehicleFormScreen> {
  final formKey = GlobalKey<FormState>();
  late VehicleKind kind = widget.vehicle?.kind ?? widget.initialKind ?? VehicleKind.car;
  late FuelType fuelType = widget.vehicle?.fuelType ?? FuelType.superFuel;
  late final name = TextEditingController(text: widget.vehicle?.name ?? '');
  late final model = TextEditingController(text: widget.vehicle?.model ?? '');
  late final plate = TextEditingController(text: widget.vehicle?.plate ?? '');
  late final consumption = TextEditingController(
      text: decimal(widget.vehicle?.consumption ?? (kind == VehicleKind.car ? 7.0 : 2.2)));
  late final odometer = TextEditingController(text: widget.vehicle?.odometer.toString() ?? '');
  late final fixed = TextEditingController(
      text: (widget.vehicle?.fixedMonthly ?? 0) > 0 ? widget.vehicle!.fixedMonthly.round().toString() : '');
  late List<MaintenanceItem> maintenance = widget.vehicle?.maintenance ?? defaultMaintenance(kind);
  bool saving = false;

  bool get isEditing => widget.vehicle != null;

  @override
  void dispose() {
    for (final c in [name, model, plate, consumption, odometer, fixed]) {
      c.dispose();
    }
    super.dispose();
  }

  void changeKind(VehicleKind value) {
    setState(() {
      kind = value;
      if (!isEditing) {
        consumption.text = decimal(value == VehicleKind.car ? 7.0 : 2.2);
        maintenance = defaultMaintenance(value);
      }
    });
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => saving = true);
    final km = parseNumber(odometer.text).round();
    // Si es nuevo, se asume que cada ítem se hizo a mitad de su vida útil.
    final items = isEditing
        ? maintenance
        : maintenance
            .map((m) => m.copyWith(lastDoneKm: (km - m.lifeKm ~/ 2).clamp(0, km < 0 ? 0 : km)))
            .toList();
    final vehicle = Vehicle(
      id: widget.vehicle?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      kind: kind,
      name: name.text.trim(),
      model: model.text.trim(),
      plate: plate.text.trim().toUpperCase(),
      consumption: parseNumber(consumption.text),
      fuelType: fuelType,
      odometer: km,
      fixedMonthly: parseNumber(fixed.text),
      maintenance: items,
    );
    try {
      await widget.store.saveVehicle(vehicle);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        showMessage(context, 'No se pudo guardar. Revisá tu conexión.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final wear = maintenance.fold(0.0, (s, m) => s + m.costPerKm);
    final fuel = parseNumber(consumption.text) / 100 * widget.store.priceFor(fuelType);
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Editar vehículo' : 'Agregar vehículo')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
          children: [
            SegmentedButton<VehicleKind>(
              segments: const [
                ButtonSegment(value: VehicleKind.car, icon: Icon(Icons.directions_car_rounded), label: Text('Auto')),
                ButtonSegment(value: VehicleKind.moto, icon: Icon(Icons.two_wheeler_rounded), label: Text('Moto')),
              ],
              selected: {kind},
              onSelectionChanged: (s) => changeKind(s.first),
            ),
            const SizedBox(height: 18),
            AppTextField(controller: name, label: 'Marca y modelo (ej.: Toyota Corolla)', icon: Icons.badge_outlined, validator: requiredValidator),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: AppTextField(controller: model, label: 'Versión y año')),
                const SizedBox(width: 10),
                Expanded(child: AppTextField(controller: plate, label: 'Patente')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: consumption,
                    label: 'Consumo L/100 km',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: positiveValidator('Ingresá el consumo'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    controller: odometer,
                    label: 'Kilometraje',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<FuelType>(
              initialValue: fuelType,
              decoration: const InputDecoration(labelText: 'Combustible', prefixIcon: Icon(Icons.local_gas_station_outlined)),
              items: [
                for (final f in FuelType.values)
                  DropdownMenuItem(value: f, child: Text('${f.label} (${money(widget.store.priceFor(f))}/L)')),
              ],
              onChanged: (f) => setState(() => fuelType = f ?? fuelType),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: fixed,
              label: 'Costos fijos por mes (seguro, patente…) — opcional',
              icon: Icons.receipt_long_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 18),
            AppCard(
              color: AppColors.blueSoft,
              child: Row(
                children: [
                  const Icon(Icons.calculate_rounded, color: AppColors.blue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Costo real estimado: ${money(fuel + wear)}/km\n(${money(fuel)} nafta + ${money(wear)} desgaste)',
                      style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            SectionTitle(
              title: 'Mantenimiento (${maintenance.length})',
              action: 'Agregar',
              onAction: () async {
                final item = await editMaintenanceItem(context, null, parseNumber(odometer.text).round());
                if (item != null) setState(() => maintenance = [...maintenance, item]);
              },
            ),
            const Text(
              'Cargamos valores de referencia. Ajustalos con lo que pagás vos.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 8),
            for (final item in maintenance)
              AppCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                onTap: () async {
                  final edited = await editMaintenanceItem(context, item, parseNumber(odometer.text).round());
                  if (edited != null) {
                    setState(() => maintenance = maintenance.map((m) => m.id == item.id ? edited : m).toList());
                  }
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('${money(item.cost)} cada ${kilometers(item.lifeKm)} · ${money(item.costPerKm)}/km',
                              style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                      onPressed: () => setState(() => maintenance = maintenance.where((m) => m.id != item.id).toList()),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            saving
                ? const Center(child: CircularProgressIndicator())
                : FilledButton(onPressed: save, child: Text(isEditing ? 'Guardar cambios' : 'Guardar vehículo')),
          ],
        ),
      ),
    );
  }
}
