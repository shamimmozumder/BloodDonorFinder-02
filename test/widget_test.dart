import 'package:flutter_test/flutter_test.dart';
import 'package:blood_donor_finder_2/app/app.dart';

void main() {
  testWidgets('Blood Donor Finder app loads',
          (WidgetTester tester) async {
        await tester.pumpWidget(const BloodDonorFinderApp());

        expect(find.text('Blood Donor Finder'), findsOneWidget);
      });
}