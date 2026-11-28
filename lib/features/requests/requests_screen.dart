import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../core/egyptian_arabic.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('طلباتي')),
    body: ref
        .watch(requestsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: FilledButton(
              onPressed: () => ref.invalidate(requestsProvider),
              child: const Text('مش قادرين نفتح طلباتك. جرّب تاني'),
            ),
          ),
          data: (requests) => requests.isEmpty
              ? const Center(
                  child: Text(
                    'لسه معندكش طلبات. اختار خدمة من الرئيسية وابدأ.',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          request.service == 'carAssistance'
                              ? Icons.car_repair
                              : Icons.plumbing,
                        ),
                        title: Text(serviceLabel(request.service)),
                        subtitle: Text(
                          '${addressLabel(request.phase, request.building)}\n${request.status == 'cancelled' ? 'اتلغى' : 'محفوظ على الموبايل ده'}',
                        ),
                        isThreeLine: true,
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => context.push('/requests/${request.id}'),
                      ),
                    );
                  },
                ),
        ),
  );
}

class RequestDetailsScreen extends ConsumerStatefulWidget {
  const RequestDetailsScreen({super.key, required this.id});
  final String id;
  @override
  ConsumerState<RequestDetailsScreen> createState() => _DetailsState();
}

class _DetailsState extends ConsumerState<RequestDetailsScreen> {
  bool _cancelling = false;

  Future<void> _cancel() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('عايز تلغي الطلب؟'),
        content: const Text('الطلب لسه موصلش لفني، ومفيش أي مبلغ اتدفع.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('خلّي الطلب'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('أيوه، الغي الطلب'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await ref.read(databaseProvider).cancel(widget.id);
      ref.invalidate(eventsProvider(widget.id));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الطلب متلغاش. جرّب تاني بعد شوية.')),
        );
      }
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('تفاصيل الطلب'),
      leading: BackButton(onPressed: () => context.go('/requests')),
    ),
    body: ref
        .watch(requestProvider(widget.id))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: FilledButton(
              onPressed: () => ref.invalidate(requestProvider(widget.id)),
              child: const Text('مش قادرين نفتح الطلب. جرّب تاني'),
            ),
          ),
          data: (request) => request == null
              ? const Center(child: Text('مش لاقيين الطلب على الموبايل ده.'))
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      serviceLabel(request.service),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Chip(
                        label: Text(
                          request.status == 'cancelled'
                              ? 'اتلغى'
                              : 'محفوظ عندك · لسه موصلش لفني',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              addressLabel(request.phase, request.building),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(gateLabel(request.gate)),
                            Text(request.locationDetails),
                            const Divider(height: 32),
                            Text(request.problem),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'دي نسخة تجريبية. الطلب محفوظ على الموبايل ده بس، ولسه مفيش فني استلمه.',
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'متابعة الطلب',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    ref
                        .watch(eventsProvider(widget.id))
                        .when(
                          loading: () => const LinearProgressIndicator(),
                          error: (_, _) => TextButton(
                            onPressed: () =>
                                ref.invalidate(eventsProvider(widget.id)),
                            child: const Text('جرّب تفتح متابعة الطلب تاني'),
                          ),
                          data: (events) => Column(
                            children: events
                                .map(
                                  (e) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.history),
                                    title: Text(activityLabel(e.action)),
                                    subtitle: Text(activityTime(e.occurredAt)),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                    if (request.status == 'requested') ...[
                      const SizedBox(height: 20),
                      OutlinedButton(
                        onPressed: _cancelling ? null : _cancel,
                        child: Text(
                          _cancelling ? 'بنلغي الطلب…' : 'الغي الطلب',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => context.go('/'),
                      child: const Text('ارجع للرئيسية'),
                    ),
                  ],
                ),
        ),
  );
}
