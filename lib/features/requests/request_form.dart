import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../core/egyptian_arabic.dart';
import 'service_request.dart';

class RequestFormScreen extends ConsumerStatefulWidget {
  const RequestFormScreen({super.key, required this.service});
  final RequestService service;
  @override
  ConsumerState<RequestFormScreen> createState() => _RequestFormState();
}

class _RequestFormState extends ConsumerState<RequestFormScreen> {
  final _form = GlobalKey<FormState>();
  final _building = TextEditingController();
  final _location = TextEditingController();
  final _problem = TextEditingController();
  static const _phase = 2;
  String? _gate;
  bool _inside = false;
  bool _saving = false;
  String? _error;

  Widget? _arabicCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) {
    if (maxLength == null) return null;
    return Text(
      arabicDigits('$currentLength / $maxLength'),
      semanticsLabel: MaterialLocalizations.of(context)
          .remainingTextFieldCharacterCount(
            (maxLength - currentLength).clamp(0, maxLength),
          ),
    );
  }

  @override
  void dispose() {
    _building.dispose();
    _location.dispose();
    _problem.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    if (!_inside) {
      setState(() => _error = 'أكد إن مكان الخدمة جوه الكمباوند الأول.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final id = await ref
          .read(databaseProvider)
          .submit(
            RequestDraft(
              service: widget.service,
              phase: _phase,
              building: _building.text,
              locationDetails: _location.text,
              problem: _problem.text,
              gate: _gate,
              insideCompound: _inside,
            ),
          );
      if (mounted) context.go('/requests/$id');
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'الطلب متحفظش. بياناتك لسه موجودة، جرّب تاني.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.service == RequestService.carAssistance;
    return Scaffold(
      appBar: AppBar(title: Text(car ? 'طلب تصليح العربية' : 'طلب سبّاك')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'الخدمة فين؟',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'في النسخة التجريبية، الطلب بيتحفظ على الموبايل ده بس ولسه مش بيوصل لفني.',
            ),
            const SizedBox(height: 24),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.holiday_village_outlined),
              title: Text('دار مصر الأندلس · المرحلة الثانية'),
              subtitle: Text('الخدمة متاحة جوه المرحلة الثانية بس.'),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.push('/plan'),
              icon: const Icon(Icons.map_outlined),
              label: const Text('شوف رقم عمارتك على الخريطة'),
            ),
            const Text(
              'اكتب رقم العمارة زي ما هو في المخطط، ووصف واضح للمكان عشان الوصول يبقى أسهل.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('building-input'),
              controller: _building,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'رقم العمارة',
                hintText: 'مثلاً: ٢٣٧',
              ),
              keyboardType: TextInputType.number,
              maxLength: 8,
              buildCounter: _arabicCounter,
              validator: (v) {
                final n = int.tryParse(normaliseDigits(v?.trim() ?? ''));
                return n == null || n <= 0
                    ? 'اكتب رقم عمارة صحيح أكبر من صفر.'
                    : null;
              },
            ),
            DropdownButtonFormField<String>(
              key: const Key('gate-input'),
              initialValue: _gate,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'بوابة الدخول (اختياري)',
              ),
              items: const [
                DropdownMenuItem(
                  value: null,
                  child: Text('هنحدد بوابة الدخول بعدين'),
                ),
                DropdownMenuItem(value: 'Gate 1', child: Text('بوابة ١')),
                DropdownMenuItem(value: 'Gate 2', child: Text('بوابة ٢')),
              ],
              onChanged: _saving ? null : (v) => setState(() => _gate = v),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('location-input'),
              controller: _location,
              enabled: !_saving,
              decoration: InputDecoration(
                labelText: car
                    ? 'العربية واقفة فين؟'
                    : 'المدخل والدور ورقم الشقة',
                hintText: car
                    ? 'مثلاً: ورا العمارة، عربية هيونداي بيضا'
                    : 'مثلاً: المدخل ب، الدور التاني، شقة ٦',
              ),
              maxLength: 300,
              buildCounter: _arabicCounter,
              validator: (v) => (v?.trim().length ?? 0) < 3
                  ? 'اكتب تفاصيل أكتر عن مكان الخدمة.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('problem-input'),
              controller: _problem,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: 'احكي لنا المشكلة'),
              minLines: 3,
              maxLines: 5,
              maxLength: 1500,
              buildCounter: _arabicCounter,
              validator: (v) => (v?.trim().length ?? 0) < 10
                  ? 'احكي لنا المشكلة في ١٠ حروف على الأقل.'
                  : null,
            ),
            CheckboxListTile(
              key: const Key('inside-checkbox'),
              contentPadding: EdgeInsets.zero,
              value: _inside,
              onChanged: _saving
                  ? null
                  : (v) => setState(() => _inside = v ?? false),
              title: const Text(
                'بأكد إن مكان الخدمة جوه دار مصر الأندلس، المرحلة الثانية.',
              ),
              subtitle: car
                  ? const Text('تصليح العربية جوه الكمباوند بس.')
                  : null,
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            FilledButton.icon(
              key: const Key('submit-request'),
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(_saving ? 'بنحفظ الطلب…' : 'احفظ الطلب'),
            ),
            const SizedBox(height: 16),
            const Text(
              'مفيش دفع في النسخة التجريبية. لما الخدمة تتفعّل، لازم توافق على السعر قبل ما الشغل يبدأ.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
