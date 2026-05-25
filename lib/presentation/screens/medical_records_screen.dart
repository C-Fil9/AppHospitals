import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/medical_record.dart';
import '../blocs/medical_record/medical_record_bloc.dart';
import '../blocs/medical_record/medical_record_event.dart';
import '../blocs/medical_record/medical_record_state.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_state.dart';

class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});
  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      _userId = authState.user.id;
      context.read<MedicalRecordBloc>().add(LoadMedicalRecords(_userId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHeader(),
          SliverToBoxAdapter(
            child: BlocBuilder<MedicalRecordBloc, MedicalRecordState>(
              builder: (context, state) {
                if (state is MedicalRecordLoading) return _loading();
                if (state is MedicalRecordError) return _error(state.message);
                if (state is MedicalRecordLoaded) {
                  if (state.records.isEmpty) return _empty();
                  return _recordsList(state.records);
                }
                return _empty();
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── HEADER ────────────────────────────────────────────────
  Widget _buildHeader() {
    return SliverAppBar(
      expandedHeight: 130,
      floating: false,
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: AppTheme.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.folder_shared_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hồ sơ bệnh án',
                              style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700)),
                          SizedBox(height: 2),
                          Text('Lịch sử khám và điều trị',
                              style: TextStyle(color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── STATES ────────────────────────────────────────────────
  Widget _loading() => SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
      );

  Widget _error(String msg) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.error_outline_rounded, color: AppTheme.errorColor, size: 48),
              const SizedBox(height: 16),
              const Text('Không thể tải dữ liệu',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(msg, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadRecords,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Thử lại'),
              ),
            ]),
          ),
        ),
      );

  Widget _empty() => SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.medical_information_outlined, color: AppTheme.textLight, size: 56),
            const SizedBox(height: 16),
            const Text('Chưa có hồ sơ bệnh án',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            const SizedBox(height: 6),
            const Text('Hồ sơ sẽ được tạo sau khi hoàn thành buổi khám',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          ]),
        ),
      );

  // ─── LIST ──────────────────────────────────────────────────
  Widget _recordsList(List<MedicalRecord> records) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        children: [
          _summaryBar(records),
          const SizedBox(height: 14),
          ...List.generate(records.length, (i) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 350 + i * 80),
              curve: Curves.easeOutCubic,
              builder: (_, v, child) => Opacity(
                opacity: v,
                child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child),
              ),
              child: _recordCard(records[i], i),
            );
          }),
        ],
      ),
    );
  }

  // ─── SUMMARY BAR ──────────────────────────────────────────
  Widget _summaryBar(List<MedicalRecord> records) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(children: [
        _statItem(Icons.description_rounded, AppTheme.primaryColor, '${records.length}', 'Hồ sơ'),
        _divider(),
        _statItem(Icons.calendar_month_rounded, AppTheme.infoColor,
            records.isNotEmpty ? DateFormat('dd/MM').format(records.first.createdAt) : '--', 'Gần nhất'),
        _divider(),
        _statItem(Icons.medication_rounded, AppTheme.successColor,
            '${records.where((r) => r.prescription.isNotEmpty).length}', 'Đơn thuốc'),
      ]),
    );
  }

  Widget _statItem(IconData icon, Color c, String val, String label) => Expanded(
        child: Column(children: [
          Icon(icon, color: c, size: 20),
          const SizedBox(height: 4),
          Text(val, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
        ]),
      );

  Widget _divider() => Container(width: 1, height: 32, color: AppTheme.dividerColor);

  // ─── RECORD CARD ──────────────────────────────────────────
  static const _colors = [Color(0xFF004179), Color(0xFF3B82F6), Color(0xFF10B981), Color(0xFF8B5CF6)];

  Widget _recordCard(MedicalRecord r, int i) {
    final color = _colors[i % _colors.length];
    return GestureDetector(
      onTap: () => _showDetail(r, color),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.cardShadow,
        ),
        child: IntrinsicHeight(
          child: Row(children: [
            // Colored side bar
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
              ),
            ),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Top row: diagnosis + date
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: color.withAlpha(25), borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.medical_services_rounded, color: color, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.diagnosis.isNotEmpty ? r.diagnosis : 'Khám bệnh',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(DateFormat('dd/MM/yyyy • HH:mm').format(r.createdAt),
                            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
                      ]),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppTheme.textLight, size: 20),
                  ]),
                  const SizedBox(height: 10),
                  // Info chips
                  Wrap(spacing: 8, runSpacing: 6, children: [
                    if (r.doctorName.isNotEmpty) _chip(Icons.person_rounded, 'BS. ${r.doctorName}', color),
                    if (r.prescription.isNotEmpty)
                      _chip(Icons.medication_rounded, '${r.prescription.length} thuốc', AppTheme.successColor),
                    if (r.notes.isNotEmpty) _chip(Icons.edit_note_rounded, 'Có lời dặn', AppTheme.warningColor),
                  ]),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: c.withAlpha(20), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: c),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  // ─── DETAIL SHEET ─────────────────────────────────────────
  void _showDetail(MedicalRecord r, Color color) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetailSheet(record: r, color: color),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
//  DETAIL BOTTOM SHEET
// ═══════════════════════════════════════════════════════════════
class _DetailSheet extends StatelessWidget {
  final MedicalRecord record;
  final Color color;
  const _DetailSheet({required this.record, required this.color});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      maxChildSize: 0.93,
      minChildSize: 0.5,
      builder: (_, sc) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppTheme.dividerColor, borderRadius: BorderRadius.circular(2)),
          ),
          // Scrollable content
          Expanded(
            child: ListView(
              controller: sc,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                _header(),
                const SizedBox(height: 18),
                _section(Icons.local_hospital_rounded, 'Chẩn đoán', AppTheme.errorColor,
                    _diagnosisContent()),
                const SizedBox(height: 12),
                _section(Icons.medication_rounded, 'Đơn thuốc', AppTheme.successColor,
                    _prescriptionContent()),
                const SizedBox(height: 12),
                _section(Icons.edit_note_rounded, 'Lời dặn bác sĩ', AppTheme.warningColor,
                    _notesContent()),
                const SizedBox(height: 12),
                _section(Icons.schedule_rounded, 'Thời gian', AppTheme.infoColor,
                    _timeContent()),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  // ─── Header card ──────────────────────────────────────────
  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withAlpha(25), color.withAlpha(8)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(14)),
          child: Icon(Icons.medical_information_rounded, color: color, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(record.diagnosis.isNotEmpty ? record.diagnosis : 'Khám bệnh',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            if (record.doctorName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.person_rounded, size: 14, color: color),
                const SizedBox(width: 4),
                Text('BS. ${record.doctorName}',
                    style: TextStyle(fontSize: 13, color: color, fontWeight: FontWeight.w500)),
              ]),
            ],
            const SizedBox(height: 4),
            Text(DateFormat('dd/MM/yyyy  •  HH:mm').format(record.createdAt),
                style: const TextStyle(fontSize: 12, color: AppTheme.textLight)),
          ]),
        ),
      ]),
    );
  }

  // ─── Section wrapper ──────────────────────────────────────
  Widget _section(IconData icon, String title, Color c, Widget content) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.dividerColor.withAlpha(120)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: c.withAlpha(25), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: c, size: 16),
          ),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c)),
        ]),
        const SizedBox(height: 12),
        content,
      ]),
    );
  }

  // ─── Diagnosis ────────────────────────────────────────────
  Widget _diagnosisContent() => Text(
        record.diagnosis.isNotEmpty ? record.diagnosis : 'Không có thông tin',
        style: const TextStyle(fontSize: 15, color: AppTheme.textPrimary, height: 1.5),
      );

  // ─── Prescription ─────────────────────────────────────────
  Widget _prescriptionContent() {
    if (record.prescription.isEmpty) {
      return const Text('Không có đơn thuốc',
          style: TextStyle(fontSize: 14, color: AppTheme.textLight, fontStyle: FontStyle.italic));
    }
    return Column(
      children: record.prescription.asMap().entries.map((e) {
        final idx = e.key + 1;
        final p = e.value;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.dividerColor.withAlpha(100)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Index badge
            Container(
              width: 28, height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.successColor.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$idx',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.successColor)),
            ),
            const SizedBox(width: 10),
            // Medicine info
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                if (p.dosage.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.straighten_rounded, size: 13, color: AppTheme.infoColor),
                    const SizedBox(width: 4),
                    Text('Liều lượng: ${p.dosage}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                  ]),
                ],
                if (p.instructions.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(children: [
                    const Icon(Icons.access_time_rounded, size: 13, color: AppTheme.warningColor),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text('Cách dùng: ${p.instructions}',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    ),
                  ]),
                ],
              ]),
            ),
          ]),
        );
      }).toList(),
    );
  }

  // ─── Notes ────────────────────────────────────────────────
  Widget _notesContent() => Text(
        record.notes.isNotEmpty ? record.notes : 'Không có ghi chú',
        style: TextStyle(
          fontSize: 14,
          color: record.notes.isNotEmpty ? AppTheme.textPrimary : AppTheme.textLight,
          height: 1.6,
          fontStyle: record.notes.isEmpty ? FontStyle.italic : FontStyle.normal,
        ),
      );

  // ─── Time ─────────────────────────────────────────────────
  Widget _timeContent() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Ngày khám', style: TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
          Text(DateFormat('dd/MM/yyyy  HH:mm').format(record.createdAt),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        ],
      );
}
