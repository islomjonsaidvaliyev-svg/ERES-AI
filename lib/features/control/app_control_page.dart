import 'package:flutter/material.dart';
import '../../core/theme/eres_colors.dart';
import '../../core/services/device_command_service.dart';
import '../vision/vision_page.dart';

class AppControlPage extends StatelessWidget {
  const AppControlPage({super.key});

  static const _apps = <({String name, String packageName, IconData icon})>[
    (name: 'Telegram', packageName: 'org.telegram.messenger', icon: Icons.send_rounded),
    (name: 'YouTube', packageName: 'com.google.android.youtube', icon: Icons.play_circle_fill_rounded),
    (name: 'Chrome', packageName: 'com.android.chrome', icon: Icons.language_rounded),
    (name: 'Maps', packageName: 'com.google.android.apps.maps', icon: Icons.map_rounded),
    (name: 'Settings', packageName: 'com.android.settings', icon: Icons.settings_rounded),
    (name: 'Gmail', packageName: 'com.google.android.gm', icon: Icons.mail_rounded),
    (name: 'Play Store', packageName: 'com.android.vending', icon: Icons.shopping_bag_rounded),
    (name: 'Camera', packageName: 'com.android.camera', icon: Icons.camera_alt_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const EresColors.obsidianBlack,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
          children: [
            const Text('App Control', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: EresColors.pureWhite)),
            const SizedBox(height: 5),
            const Text('Telefon ilovalarini o‘zingiz boshqaring', style: TextStyle(color: EresColors.mutedGray)),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [EresColors.charcoalSurface, EresColors.charcoalSurface]),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const EresColors.slateBorder),
              ),
              child: Row(children: [
                const Icon(Icons.auto_awesome_rounded, size: 30, color: EresColors.electricViolet),
                const SizedBox(width: 12),
                const Expanded(child: Text('ERES buyruqni qabul qiladi. Ilova ochilishi Android tomonidan tekshiriladi.', style: TextStyle(color: EresColors.neutralStone, height: 1.4))),
              ]),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              icon: const Icon(Icons.document_scanner_rounded),
              label: const Text('ERES Vision — rasmni tahlil qilish'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54), foregroundColor: const EresColors.electricViolet),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VisionPage())),
            ),
            const SizedBox(height: 22),
            const Text('Ilovalar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: EresColors.pureWhite)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _apps.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.55),
              itemBuilder: (context, index) {
                final app = _apps[index];
                return Material(
                  color: EresColors.charcoalSurface,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      try {
                        await DeviceCommandService.openPackage(app.packageName);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${app.name} ochish so‘rovi yuborildi.')));
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        Icon(app.icon, color: const EresColors.electricViolet, size: 25),
                        const SizedBox(width: 10),
                        Expanded(child: Text(app.name, style: const TextStyle(fontWeight: FontWeight.w700, color: EresColors.pureWhite))),
                        const Icon(Icons.open_in_new_rounded, size: 15, color: EresColors.mutedGray),
                      ]),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            const Text('Ba’zi ilovalar qurilmada o‘rnatilmagan yoki ishlab chiqaruvchi tomonidan boshqa paket nomidan foydalanishi mumkin.', style: TextStyle(color: EresColors.mutedGray, fontSize: 11, height: 1.4)),
          ],
        ),
      ),
    );
  }
}
