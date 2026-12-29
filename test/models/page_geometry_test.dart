import 'package:flutter_test/flutter_test.dart';
import 'package:professional_exam_editor/models/exam_document.dart';
import 'package:professional_exam_editor/models/page_geometry.dart';

void main() {
  group('PageSize', () {
    test('accepts portrait A4, landscape A4, and non-A4 dimensions unchanged',
        () {
      final portrait = PageSize(595.275590551, 841.889763780);
      final landscape = PageSize(841.889763780, 595.275590551);
      final nonA4 = PageSize(720.125, 960.875);

      expect(portrait.widthNpp, 595.275590551);
      expect(portrait.heightNpp, 841.889763780);
      expect(landscape.widthNpp, 841.889763780);
      expect(landscape.heightNpp, 595.275590551);
      expect(nonA4.widthNpp, 720.125);
      expect(nonA4.heightNpp, 960.875);
      expect(isoA4PageSizeNpp, portrait);
      expect(nppPerInch, 72.0);
    });

    test('rejects invalid width and height values', () {
      const invalidValues = <double>[
        0,
        -1,
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ];

      for (final value in invalidValues) {
        expect(() => PageSize(value, 10), throwsArgumentError);
        expect(() => PageSize(10, value), throwsArgumentError);
      }
    });

    test('supports value equality, hashCode, and a useful string form', () {
      final first = PageSize(10.25, 20.5);
      final second = PageSize(10.25, 20.5);

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first.toString(), contains('10.25'));
    });
  });

  group('PagePoint', () {
    test('accepts positive, zero, negative, and fractional coordinates', () {
      final point = PagePoint(-12.75, 0);

      expect(point.xNpp, -12.75);
      expect(point.yNpp, 0);
      expect(PagePoint(1.125, 2.875), PagePoint(1.125, 2.875));
    });

    test('rejects NaN and both infinities on either axis', () {
      const invalidValues = <double>[
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ];

      for (final value in invalidValues) {
        expect(() => PagePoint(value, 1), throwsArgumentError);
        expect(() => PagePoint(1, value), throwsArgumentError);
      }
    });

    test('supports value equality, hashCode, and toString', () {
      final first = PagePoint(-1.25, 2.5);
      final second = PagePoint(-1.25, 2.5);

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first.toString(), contains('-1.25'));
    });
  });

  group('PageRect', () {
    test('preserves negative, out-of-page, fractional, and zero extents', () {
      final rect = PageRect(-1.25, 900.5, 0, 12.375);

      expect(rect.xNpp, -1.25);
      expect(rect.yNpp, 900.5);
      expect(rect.widthNpp, 0);
      expect(rect.heightNpp, 12.375);
      expect(rect.rightNpp, -1.25);
      expect(rect.bottomNpp, 912.875);
    });

    test('accepts zero width and height', () {
      expect(PageRect(0, 0, 0, 0), PageRect(0, 0, 0, 0));
    });

    test('rejects negative width or height', () {
      expect(() => PageRect(0, 0, -0.01, 1), throwsArgumentError);
      expect(() => PageRect(0, 0, 1, -0.01), throwsArgumentError);
    });

    test('rejects non-finite values in every field', () {
      const invalidValues = <double>[
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ];

      for (final value in invalidValues) {
        expect(() => PageRect(value, 0, 1, 1), throwsArgumentError);
        expect(() => PageRect(0, value, 1, 1), throwsArgumentError);
        expect(() => PageRect(0, 0, value, 1), throwsArgumentError);
        expect(() => PageRect(0, 0, 1, value), throwsArgumentError);
      }
    });

    test('supports value equality, hashCode, and toString', () {
      final first = PageRect(-1.5, 2.25, 3.5, 4.75);
      final second = PageRect(-1.5, 2.25, 3.5, 4.75);

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first.toString(), contains('widthNpp: 3.5'));
    });
  });

  group('page containment predicate', () {
    final page = PageSize(100, 200);

    test('accepts rectangles inside the page and touching its edges', () {
      expect(
        isPageRectWithinPage(PageRect(10, 20, 30, 40), page),
        isTrue,
      );
      expect(
        isPageRectWithinPage(PageRect(0, 0, 100, 200), page),
        isTrue,
      );
      expect(
        isPageRectWithinPage(PageRect(100, 200, 0, 0), page),
        isTrue,
      );
    });

    test('rejects partial, complete, and negative-origin overflow', () {
      expect(
        isPageRectWithinPage(PageRect(99, 10, 2, 2), page),
        isFalse,
      );
      expect(
        isPageRectWithinPage(PageRect(101, 201, 1, 1), page),
        isFalse,
      );
      expect(
        isPageRectWithinPage(PageRect(-0.01, 0, 1, 1), page),
        isFalse,
      );
      expect(
        isPageRectWithinPage(PageRect(0, -0.01, 1, 1), page),
        isFalse,
      );
    });

    test('returns false when far-edge addition overflows to infinity', () {
      final hugePage = PageSize(double.maxFinite, double.maxFinite);
      final rect = PageRect(double.maxFinite, 0, double.maxFinite, 1);

      expect(isPageRectWithinPage(rect, hugePage), isFalse);
    });

    test('does not alter rectangle values', () {
      final rect = PageRect(-2.5, 3.25, 105.75, 8.5);
      final before = PageRect(
        rect.xNpp,
        rect.yNpp,
        rect.widthNpp,
        rect.heightNpp,
      );

      expect(isPageRectWithinPage(rect, page), isFalse);
      expect(rect, before);
    });
  });

  group('Schema v1 characterization', () {
    test('preserves page and element dimensions and coordinates exactly', () {
      const pageWidth = 595.275590551;
      const pageHeight = 842.125;
      const elementX = -12.375;
      const elementY = 24.625;
      const elementWidth = 301.875;
      const elementHeight = 45.125;

      final original = ExamDocument(
        id: 'g02-schema-v1-characterization',
        title: 'G02 characterization',
        subject: 'Geometry',
        createdAt: DateTime.utc(2026, 12, 29),
        pages: const [
          ExamPage(
            width: pageWidth,
            height: pageHeight,
            elements: [
              ExamElement(
                id: 'fractional-negative-element',
                type: 'text',
                x: elementX,
                y: elementY,
                width: elementWidth,
                height: elementHeight,
                content: 'Schema v1 unchanged',
              ),
            ],
          ),
        ],
      );

      final restored = ExamDocument.fromMap(original.toMap());
      final page = restored.pages.single;
      final element = page.elements.single;

      expect(restored.schemaVersion, 1);
      expect(page.width, pageWidth);
      expect(page.height, pageHeight);
      expect(element.x, elementX);
      expect(element.y, elementY);
      expect(element.width, elementWidth);
      expect(element.height, elementHeight);
      expect(element.content, 'Schema v1 unchanged');
    });
  });
}
