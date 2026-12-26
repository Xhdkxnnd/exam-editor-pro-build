import 'package:flutter_test/flutter_test.dart';
import 'package:professional_exam_editor/core/admission/admission_candidate.dart';
import 'package:professional_exam_editor/core/admission/document_core_admission.dart';
import 'package:professional_exam_editor/core/admission/engine_validation.dart';
import 'package:professional_exam_editor/core/admission/value_objects.dart';
import 'package:professional_exam_editor/core/persistence/persistence_commit_contract.dart';

void main() {
  group('PersistenceCommitContract', () {
    test('copies and exposes accepted-state bytes as an immutable value', () {
      final source = <int>[1, 2, 3];
      final receipt = DocumentCoreAdmission().admit(
        AdmissionCandidate(
          documentId: DocumentId('doc-1'),
          baseRevision: Revision(0),
          operationId: OperationId('op-1'),
          candidateDigest: CandidateDigest('opaque-digest'),
          requiredEngineIds: const ['E1'],
          engineValidations: [
            EngineValidationResult(engineId: 'E1', passed: true),
          ],
        ),
      );
      final request = PersistenceCommitRequest(
        admissionReceipt: receipt,
        documentId: DocumentId('doc-1'),
        expectedBaseRevision: Revision(0),
        operationId: OperationId('op-1'),
        candidateDigest: CandidateDigest('opaque-digest'),
        acceptedStateBytes: source,
      );

      source[0] = 99;

      expect(request.acceptedStateBytes, [1, 2, 3]);
      expect(
        () => request.acceptedStateBytes[0] = 7,
        throwsUnsupportedError,
      );
      expect(PersistenceCommitContract.initialRevision, Revision(0));
    });

    test('does not claim to calculate or validate CandidateDigest', () {
      final digest = CandidateDigest('caller-supplied-opaque-value');
      expect(digest.value, 'caller-supplied-opaque-value');
      // Digest-to-content binding is intentionally deferred in P-L1-01a.
    });
  });
}
