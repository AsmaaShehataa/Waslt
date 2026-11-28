import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/egyptian_arabic.dart';
import 'data/providers.dart';
import 'features/requests/request_form.dart';
import 'features/requests/requests_screen.dart';
import 'features/requests/service_request.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/new/:service',
        builder: (_, state) {
          final service = state.pathParameters['service'];
          if (service != 'car' && service != 'plumbing') {
            return const UnknownServiceScreen();
          }
          return RequestFormScreen(
            service: service == 'car'
                ? RequestService.carAssistance
                : RequestService.plumbing,
          );
        },
      ),
      GoRoute(path: '/requests', builder: (_, _) => const RequestsScreen()),
      GoRoute(
        path: '/requests/:id',
        builder: (_, state) =>
            RequestDetailsScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/plan', builder: (_, _) => const BuildingPlanScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class WasltApp extends ConsumerWidget {
  const WasltApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'وصلت',
    locale: const Locale('ar', 'EG'),
    supportedLocales: const [Locale('ar', 'EG')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF225B4E)),
      scaffoldBackgroundColor: const Color(0xFFF6F7F2),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF6F7F2)),
    ),
    routerConfig: ref.watch(routerProvider),
  );
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('وصلت')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'دار مصر الأندلس · المرحلة الثانية',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Text(
              'خدماتك لحد عندك',
              style: Theme.of(context).textTheme.headlineLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('سبّاك لبيتك وتصليح لعربيتك، وكل ده جوه الكمباوند.'),
            const SizedBox(height: 24),
            Card(
              color: const Color(0xFFE4EDDF),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.holiday_village_outlined, size: 40),
                    const SizedBox(height: 16),
                    Text(
                      'محتاج مساعدة في إيه؟',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'اختار الخدمة، اكتب رقم عمارتك، واحكي لنا المشكلة.',
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'نسخة تجريبية: الطلب بيتحفظ عندك بس. لسه مش بيوصل لفني ومفيش دفع.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _ServiceCard(
              icon: Icons.car_repair,
              title: 'تصليح العربية',
              subtitle: 'البطارية نامت؟ الكاوتش نام؟ العربية مش بتدور؟ الخدمة جوه الكمباوند بس.',
              onTap: () => context.push('/new/car'),
            ),
            const SizedBox(height: 10),
            _ServiceCard(
              icon: Icons.plumbing,
              title: 'سبّاك',
              subtitle: 'تسريب ميّه، حوض مسدود، حنفية أو سيفون محتاج يتصلّح.',
              onTap: () => context.push('/new/plumbing'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('requests-button'),
              onPressed: () => context.push('/requests'),
              icon: const Icon(Icons.receipt_long),
              label: const Text('طلباتي'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/plan'),
              icon: const Icon(Icons.map_outlined),
              label: const Text('شوف خريطة العمارات'),
            ),
            const SizedBox(height: 12),
            ref
                .watch(requestsProvider)
                .when(
                  data: (requests) => Text(
                    savedRequestCount(
                      requests.where((r) => r.status == 'requested').length,
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => TextButton(
                    onPressed: () => ref.invalidate(requestsProvider),
                    child: const Text('مش قادرين نفتح الطلبات. جرّب تاني'),
                  ),
                ),
            const SizedBox(height: 16),
            const Text('الخدمة حاليًا في دار مصر الأندلس، المرحلة الثانية بس.'),
          ],
        ),
      ),
    ),
  );
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      leading: Icon(icon, size: 32),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    ),
  );
}

class BuildingPlanScreen extends StatelessWidget {
  const BuildingPlanScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('خريطة عمارات المرحلة الثانية')),
    body: Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'كبّر الخريطة بصباعين عشان تشوف رقم عمارتك. دي صورة للمخطط، مش تحديد موقع مباشر.',
          ),
        ),
        Expanded(
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 8,
            child: Center(
              child: Image.asset(
                'assets/maps/phase_2.webp',
                semanticLabel: 'مخطط المرحلة الثانية بأرقام العمارات والبوابات',
                errorBuilder: (_, _, _) =>
                    const Text('الخريطة مش بتفتح دلوقتي. جرّب تاني بعد شوية.'),
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'استعين برقم العمارة ومعلم واضح جنبك. لو مش متأكد من البوابة، سيبها ونحددها بعدين.',
            style: TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class UnknownServiceScreen extends StatelessWidget {
  const UnknownServiceScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الخدمة دي مش موجودة')),
    body: Center(
      child: TextButton(
        onPressed: () => context.go('/'),
        child: const Text('اختار خدمة من الرئيسية'),
      ),
    ),
  );
}
