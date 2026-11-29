// Perfil (07) y sus pantallas: editar perfil (23), configuración (08),
// ayuda (31), términos (32), privacidad (33), compartir (34) y calificar (35).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/vehicle.dart';
import '../state/app_store.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'trip_screens.dart';

/// Enlace público de la demo web (GitHub Pages).
const appLink = 'https://francomatt04.github.io/auto-y-motos-nombre-provisorio-/';

/// 07 · Perfil.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key, required this.store, required this.onVehicles, required this.onLogout});
  final AppStore store;
  final VoidCallback onVehicles;
  final VoidCallback onLogout;

  void _open(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const PageHeading(title: 'Mi perfil'),
          const SizedBox(height: 16),
          AppCard(
            onTap: () => _open(context, EditProfileScreen(store: store)),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.blueSoft,
                  child: Text(store.userName.isEmpty ? '?' : store.userName[0].toUpperCase(),
                      style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 24)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(store.userName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: AppColors.navy)),
                      const SizedBox(height: 2),
                      Text(store.isCloud ? (store.email ?? '') : 'Modo demostración',
                          style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, color: AppColors.blue),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: MetricCard(label: 'Viajes', value: '${store.trips.length}', icon: Icons.route_rounded)),
              const SizedBox(width: 10),
              Expanded(child: MetricCard(label: 'Ahorro total', value: money(store.totalSavings), icon: Icons.savings_outlined, color: AppColors.green)),
            ],
          ),
          const SectionTitle(title: 'Cuenta'),
          MenuTile(icon: Icons.directions_car_outlined, title: 'Mis vehículos', onTap: onVehicles),
          MenuTile(icon: Icons.history_rounded, title: 'Historial de viajes', onTap: () => _open(context, HistoryScreen(store: store))),
          MenuTile(
            icon: Icons.local_gas_station_outlined,
            title: 'Precios de combustible',
            subtitle: 'Nafta súper ${money(store.priceFor(FuelType.superFuel))}/L',
            onTap: () => _open(context, SettingsScreen(store: store)),
          ),
          const SectionTitle(title: 'Ayuda y más'),
          MenuTile(icon: Icons.help_outline_rounded, title: 'Ayuda y preguntas frecuentes', onTap: () => _open(context, const HelpScreen())),
          MenuTile(icon: Icons.ios_share_rounded, title: 'Compartir la app', onTap: () => _open(context, const ShareScreen())),
          MenuTile(icon: Icons.star_outline_rounded, title: 'Calificar la app', color: AppColors.orange, onTap: () => _open(context, RateScreen(store: store))),
          MenuTile(icon: Icons.description_outlined, title: 'Términos y condiciones', color: AppColors.muted, onTap: () => _open(context, const TermsScreen())),
          MenuTile(icon: Icons.shield_outlined, title: 'Política de privacidad', color: AppColors.muted, onTap: () => _open(context, const PrivacyScreen())),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.red),
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded),
            label: Text(store.isCloud ? 'Cerrar sesión' : 'Salir de la demo'),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text('¿Auto o Moto? v1.0 · UCA Mendoza · Trabajo Final 2026',
                style: TextStyle(color: AppColors.muted, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}

/// 23 · Editar perfil.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.store});
  final AppStore store;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final name = TextEditingController(text: widget.store.userName);
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    await widget.store.updateName(name.text.trim());
    if (!mounted) return;
    Navigator.pop(context);
    showMessage(context, 'Perfil actualizado.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.blueSoft,
                child: Text(widget.store.userName.isEmpty ? '?' : widget.store.userName[0].toUpperCase(),
                    style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800, fontSize: 34)),
              ),
            ),
            const SizedBox(height: 24),
            AppTextField(controller: name, label: 'Nombre', icon: Icons.person_outline_rounded, validator: requiredValidator),
            const SizedBox(height: 12),
            AppTextField(
              controller: TextEditingController(text: widget.store.email ?? 'Sin cuenta (modo demo)'),
              label: 'Correo electrónico',
              icon: Icons.mail_outline_rounded,
              enabled: false,
            ),
            const SizedBox(height: 8),
            const Text('El correo no se puede cambiar desde la app.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
            const SizedBox(height: 24),
            FilledButton(onPressed: save, child: const Text('Guardar cambios')),
          ],
        ),
      ),
    );
  }
}

/// 08 · Configuración: precios de combustible.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});
  final AppStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final controllers = {
    for (final f in FuelType.values) f: TextEditingController(text: widget.store.priceFor(f).round().toString()),
  };

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    final prices = <FuelType, double>{};
    for (final e in controllers.entries) {
      final v = parseNumber(e.value.text);
      if (v > 0) prices[e.key] = v;
    }
    await widget.store.updateFuelPrices(prices);
    if (!mounted) return;
    Navigator.pop(context);
    showMessage(context, 'Precios actualizados.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Precio del combustible por litro',
              style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('Se usan para calcular el costo de nafta de cada viaje.', style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 16),
          for (final f in FuelType.values) ...[
            AppTextField(
              controller: controllers[f],
              label: f.label,
              icon: Icons.local_gas_station_outlined,
              keyboardType: TextInputType.number,
              suffix: const Padding(padding: EdgeInsets.all(14), child: Text('\$/L')),
            ),
            const SizedBox(height: 12),
          ],
          TextButton.icon(
            onPressed: () => setState(() {
              for (final f in FuelType.values) {
                controllers[f]!.text = defaultFuelPrices[f]!.round().toString();
              }
            }),
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Volver a los valores de referencia'),
          ),
          const SizedBox(height: 8),
          const InfoBanner(
            icon: Icons.info_outline_rounded,
            text: 'Valores de referencia: Mendoza, septiembre de 2026 (nafta súper \$2.100/L).',
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: save, child: const Text('Guardar')),
        ],
      ),
    );
  }
}

/// 31 · Ayuda y preguntas frecuentes.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const faqs = [
    (
      '¿Qué es el "costo real" por km?',
      'Es la suma de lo que gastás en combustible por km más el desgaste: aceite, cubiertas, frenos, service, etc. '
          'Cada repuesto se divide por los km que dura: costo_km = nafta_km + Σ(costo / vida útil).'
    ),
    (
      '¿Por qué la moto no es tanto más barata como pensaba?',
      'Porque la moto cambia aceite cada 3.000 km (el auto cada 10.000) y sus cubiertas y transmisión duran menos. '
          'Solo con nafta el auto parece 3 veces más caro; con el desgaste, la diferencia es cerca de 2 veces.'
    ),
    (
      '¿De dónde salen los valores de mantenimiento?',
      'Al agregar un vehículo cargamos valores de referencia de Mendoza 2026. Podés editar cada ítem con lo que pagás vos.'
    ),
    (
      '¿Por qué no se suman el seguro y la patente al viaje?',
      'Porque se pagan igual aunque no uses el vehículo. Los mostramos aparte, en el detalle de cada vehículo.'
    ),
    (
      '¿Cómo se calcula la distancia?',
      'Con el botón "Estimar" buscamos el origen y el destino y calculamos la distancia en línea recta ×1,3 (las calles no son rectas). '
          'Siempre podés corregir los km a mano.'
    ),
    (
      '¿Cuándo me avisa del clima?',
      'Si hay lluvia, tormenta, nieve, viento fuerte, mucho frío o calor extremo, la app recomienda el auto aunque la moto sea más barata.'
    ),
    (
      '¿Mis datos se guardan?',
      'Con cuenta, se guardan en la nube (Firebase) y los ves desde cualquier dispositivo. En modo demo se pierden al cerrar.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayuda')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const InfoBanner(
            icon: Icons.support_agent_rounded,
            title: '¿Necesitás ayuda?',
            text: 'Acá están las preguntas más comunes. Si no encontrás la respuesta, escribinos desde "Calificar la app".',
          ),
          const SizedBox(height: 14),
          for (final f in faqs)
            AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: EdgeInsets.zero,
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  children: [Text(f.$2, style: const TextStyle(color: AppColors.muted, height: 1.45))],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegalText extends StatelessWidget {
  const _LegalText({required this.title, required this.sections});
  final String title;
  final List<(String, String)> sections;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Última actualización: noviembre de 2026', style: TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 12),
          for (final s in sections) ...[
            Text(s.$1, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 15)),
            const SizedBox(height: 6),
            Text(s.$2, style: const TextStyle(color: AppColors.ink, height: 1.5)),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

/// 32 · Términos y condiciones.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _LegalText(
        title: 'Términos y condiciones',
        sections: [
          ('1. Qué es la app', '¿Auto o Moto? es un prototipo académico de la Licenciatura en Comunicación Digital e Interactiva (UCA Mendoza) que estima el costo de los viajes en auto y en moto.'),
          ('2. Valores estimativos', 'Los costos son estimaciones basadas en los datos que cargás y en valores de referencia. No reemplazan el presupuesto de un taller ni constituyen asesoramiento financiero.'),
          ('3. Clima', 'La información meteorológica proviene de Open-Meteo y puede no reflejar condiciones locales exactas. La decisión de viajar en moto es siempre del usuario.'),
          ('4. Cuenta', 'Sos responsable de mantener tu contraseña segura. Podés dejar de usar la app y pedir la eliminación de tus datos en cualquier momento.'),
          ('5. Cambios', 'Estos términos pueden actualizarse. Te avisaremos dentro de la app cuando haya cambios importantes.'),
        ],
      );
}

/// 33 · Política de privacidad.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => const _LegalText(
        title: 'Política de privacidad',
        sections: [
          ('Qué datos guardamos', 'Tu nombre, correo, los vehículos que cargás, tus viajes y los precios de combustible que configurás.'),
          ('Dónde se guardan', 'En Google Firebase (Authentication y Cloud Firestore), en servidores de São Paulo. Cada usuario solo puede leer y modificar sus propios datos.'),
          ('Ubicación', 'Solo se usa si tocás "Usar mi ubicación", para estimar la distancia y consultar el clima. No se guarda tu posición.'),
          ('Con quién se comparten', 'Con nadie. No vendemos ni compartimos tus datos con terceros ni mostramos publicidad.'),
          ('Tus derechos', 'Podés editar o borrar tus vehículos y viajes desde la app, y pedir la eliminación de tu cuenta escribiendo a los autores del proyecto.'),
        ],
      );
}

/// 34 · Compartir la app.
class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const message = '¿Auto o moto? Calculá el costo real de tus viajes (nafta + desgaste): $appLink';
    return Scaffold(
      appBar: AppBar(title: const Text('Compartir')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            height: 180,
            decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(24)),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.directions_car_filled_rounded, size: 64, color: AppColors.blue),
                SizedBox(width: 8),
                Icon(Icons.share_rounded, size: 40, color: AppColors.navy),
                SizedBox(width: 8),
                Icon(Icons.two_wheeler_rounded, size: 64, color: AppColors.orange),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text('Compartí ¿Auto o Moto?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 8),
          const Text('Ayudá a tus amigos a saber cuánto les cuesta de verdad cada viaje.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
          const SizedBox(height: 22),
          AppCard(
            child: Row(
              children: [
                const Expanded(child: Text(appLink, style: TextStyle(color: AppColors.blue, fontSize: 12.5))),
                IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () async {
                    await Clipboard.setData(const ClipboardData(text: appLink));
                    if (context.mounted) showMessage(context, 'Enlace copiado.');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: message));
              if (context.mounted) showMessage(context, 'Mensaje copiado: pegalo en WhatsApp o donde quieras.');
            },
            icon: const Icon(Icons.message_rounded),
            label: const Text('Copiar mensaje para compartir'),
          ),
        ],
      ),
    );
  }
}

/// 35 · Calificar la app.
class RateScreen extends StatefulWidget {
  const RateScreen({super.key, required this.store});
  final AppStore store;

  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  int stars = 0;
  final comment = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (stars == 0) {
      showMessage(context, 'Elegí de 1 a 5 estrellas.');
      return;
    }
    setState(() => sending = true);
    try {
      await widget.store.sendFeedback(stars, comment.text.trim());
      if (!mounted) return;
      Navigator.pop(context);
      showMessage(context, '¡Gracias por tu calificación!');
    } catch (_) {
      if (mounted) {
        setState(() => sending = false);
        showMessage(context, 'No se pudo enviar. Revisá tu conexión.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['', 'Mala', 'Regular', 'Buena', 'Muy buena', '¡Excelente!'];
    return Scaffold(
      appBar: AppBar(title: const Text('Calificar la app')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.star_rounded, size: 72, color: AppColors.orange),
          const SizedBox(height: 10),
          const Text('¿Qué te parece ¿Auto o Moto?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  iconSize: 42,
                  onPressed: () => setState(() => stars = i),
                  icon: Icon(i <= stars ? Icons.star_rounded : Icons.star_border_rounded, color: AppColors.orange),
                ),
            ],
          ),
          Text(labels[stars], textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          TextField(
            controller: comment,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'Contanos qué mejorarías (opcional)'),
          ),
          const SizedBox(height: 18),
          sending
              ? const Center(child: CircularProgressIndicator())
              : FilledButton(onPressed: send, child: const Text('Enviar')),
          if (!widget.store.isCloud) ...[
            const SizedBox(height: 10),
            const Text('En modo demo la calificación no se guarda.',
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
