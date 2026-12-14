import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:taskdek_flutter/core/constants/app_constants.dart';
import 'package:taskdek_flutter/core/theme/app_theme.dart';
import 'package:taskdek_flutter/core/utils/image_compressor.dart';
import 'package:taskdek_flutter/core/widgets/state_views.dart';
import 'package:taskdek_flutter/core/widgets/ticket_badges.dart';
import 'package:taskdek_flutter/core/widgets/ticket_card.dart';
import 'package:taskdek_flutter/models/ticket_model.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets('AppStateView renders empty and error states with semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppStateView.error(
            title: 'Terjadi kesalahan',
            message: 'Gagal memuat data',
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Terjadi kesalahan'), findsOneWidget);
    expect(find.text('Gagal memuat data'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    expect(retried, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: AppStateView.empty(
            title: 'Belum ada tiket',
            message: 'Ajukan tiket pertama Anda',
          ),
        ),
      ),
    );

    expect(find.text('Belum ada tiket'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('TicketCard and StatusBadge expose screen-reader labels', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final now = DateTime(2026, 12, 14, 10, 30);
    final ticket = TicketModel(
      id: '11111111-1111-4111-8111-111111111111',
      ticketCode: 'TD-2026-0001',
      requesterId: '22222222-2222-4222-8222-222222222222',
      categoryId: '33333333-3333-4333-8333-333333333333',
      title: 'Printer Lab 3 macet',
      description: 'Kertas tersangkut saat mencetak laporan',
      priority: AppConstants.pHigh,
      status: AppConstants.sInProgress,
      createdAt: now,
      updatedAt: now,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              StatusBadge(
                status: AppConstants.sResolved,
                brightness: Brightness.light,
              ),
              TicketCard(ticket: ticket, onTap: () {}),
            ],
          ),
        ),
      ),
    );

    expect(find.bySemanticsLabel('Status: Resolved'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'Tiket TD-2026-0001.*Printer Lab 3 macet')),
      findsOneWidget,
    );
    handle.dispose();
  });

  test('ImageCompressor.formatSize formats B, KB, and MB', () {
    expect(ImageCompressor.formatSize(512), '512 B');
    expect(ImageCompressor.formatSize(204800), '200 KB');
    expect(ImageCompressor.formatSize(1572864), '1.5 MB');
  });
}
