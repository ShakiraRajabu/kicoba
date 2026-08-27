import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kicoba_mobile/pages/admin/Loans/loan_applications/create_loan_application_modal.dart';
import 'package:kicoba_mobile/pages/admin/Loans/loan_products/create_product_modal.dart';
import 'package:kicoba_mobile/pages/admin/Loans/loan_products/edit_product_modal.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

Future<void> main() async {
  testWidgets('modal probe', (tester) async {
    final errors = <String>[];
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;

    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      final msg = d.toString();
      if (msg.contains('overflowed')) {
        String culprit = '?';
        final cw = RegExp(r'error-causing widget was:?\s*\n\s*(\S+)').firstMatch(msg);
        final cr = RegExp(r'creator: ([^#\n]+)').firstMatch(msg);
        if (cw != null) {
          culprit = cw.group(1)!;
        } else if (cr != null) {
          culprit = cr.group(1)!.trim();
        }
        final fh = RegExp(r'(\w+\.dart):(\d+)').firstMatch(msg);
        if (fh != null) culprit += ' (${fh.group(1)}:${fh.group(2)})';
        final m = RegExp(r'overflowed by ([\d.]+)').firstMatch(msg)?.group(1) ?? '?';
        errors.add('$m px | $culprit');
      }
    };

    Future<void> pump(String name, Widget w) async {
      await tester.pumpWidget(_wrap(w));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    void noop() {}
    try {
      await pump('CreateLoanApp', CreateLoanApplicationModal(
        members: const [],
        products: const [],
        onApplicationCreated: () {},
      ));
    } catch (e) {
      errors.add('CreateLoanApp failed to build: ${e.toString().split('\n').first}');
    }
    try {
      await pump('CreateProduct', CreateProductModal(onProductCreated: noop));
    } catch (e) {
      errors.add('CreateProduct failed to build: ${e.toString().split('\n').first}');
    }
    try {
      await pump('EditProduct', EditProductModal(product: {}, onProductUpdated: noop));
    } catch (e) {
      errors.add('EditProduct failed to build: ${e.toString().split('\n').first}');
    }
    FlutterError.onError = prev;
    tester.view.reset();

    File('overflow_report.txt').writeAsStringSync(
      ['=== MODAL OVERFLOW REPORTS ===', ...errors.toSet(), 'END'].join('\n'),
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}

