import 'package:flutter_test/flutter_test.dart';
import 'package:professional_exam_editor/core/admission/admission_candidate.dart';
import 'package:professional_exam_editor/core/admission/document_core_admission.dart';
import 'package:professional_exam_editor/core/admission/engine_validation.dart';
import 'package:professional_exam_editor/core/admission/value_objects.dart';
import 'package:professional_exam_editor/core/persistence/persistence_commit_contract.dart';
import 'package:professional_exam_editor/data/persistence/in_memory_persistence_store.dart';
import 'package:professional_exam_editor/data/persistence/persistence_store.dart';

void main() {
  group('InMemoryPersistenceStore contract reference', () {
    final admission = DocumentCoreAdmission();

    PersistenceCommitRequest request({
      String document = 'doc-1',
      int baseRevision = 0,
      String operation = 'op-1',
      String digest = 'digest-1',
      List<int> bytes = const [10, 20, 30],
      bool accepted = true,
      String? receiptOperation,
    }) {
      final documentId = DocumentId(document);
      final revision = Revision(baseRevision);
      final operationId = OperationId(operation);
      final candidateDigest = CandidateDigest(digest);
      final receipt = admission.admit(
        AdmissionCandidate(
          documentId: documentId,
          baseRevision: revision,
          operationId: OperationId(receiptOperation ?? operation),
          candidateDigest: candidateDigest,
          requiredEngineIds: const ['E1'],
          engineValidations: [
            EngineValidationResult(engineId: 'E1', passed: accepted),
          ],
        ),
      );
      return PersistenceCommitRequest(
        admissionReceipt: receipt,
        documentId: documentId,
        expectedBaseRevision: revision,
        operationId: operationId,
        candidateDigest: candidateDigest,
        acceptedStateBytes: bytes,
      );
    }

    test('verifies admission before writing and rejects a rejected receipt', () async {
      final store = InMemoryPersistenceStore();
      final result = await store.commit(request(accepted: false));

      expect(result.status, PersistenceCommitStatus.notCommitted);
      expect(await store.readDocument(DocumentId('doc-1')), isNull);
      expect(
        (await store.getOperation(OperationId('op-1'))).status,
        PersistenceCommitStatus.notCommitted,
      );
    });

    test('rejects a receipt whose operation identity does not match before writing',
        () async {
      final store = InMemoryPersistenceStore();
      final result = await store.commit(
        request(operation: 'op-request', receiptOperation: 'op-receipt'),
      );

      expect(result.status, PersistenceCommitStatus.notCommitted);
      expect(await store.readDocument(DocumentId('doc-1')), isNull);
    });

    test('first commit starts from revision zero and publishes revision one', () async {
      final store = InMemoryPersistenceStore();
      final result = await store.commit(request());

      expect(result.status, PersistenceCommitStatus.committed);
      expect(result.record!.documentId, DocumentId('doc-1'));
      expect(result.record!.revision, Revision(1));
      expect(result.record!.operationId, OperationId('op-1'));
      expect(result.record!.candidateDigest, CandidateDigest('digest-1'));
      expect(result.record!.acceptedStateBytes, [10, 20, 30]);

      final document = await store.readDocument(DocumentId('doc-1'));
      expect(document!.revision, Revision(1));
      expect(document.acceptedStateBytes, [10, 20, 30]);
    });

    test('uses strict compare-and-swap against the current durable revision', () async {
      final store = InMemoryPersistenceStore();
      expect(
        (await store.commit(request())).status,
        PersistenceCommitStatus.committed,
      );

      final stale = await store.commit(
        request(operation: 'op-2', baseRevision: 0, bytes: const [40]),
      );

      expect(stale.status, PersistenceCommitStatus.notCommitted);
      expect((await store.readDocument(DocumentId('doc-1')))!.revision, Revision(1));
    });

    test('allows only one of two competing commits against the same revision', () async {
      final store = InMemoryPersistenceStore();
      final results = await Future.wait([
        store.commit(request(operation: 'op-a', bytes: const [1])),
        store.commit(request(operation: 'op-b', bytes: const [2])),
      ]);

      expect(
        results.where((r) => r != null && r.status == PersistenceCommitStatus.committed),
        hasLength(1),
      );
      expect(
        results.where((r) => r != null && r.status == PersistenceCommitStatus.notCommitted),
        hasLength(1),
      );
      expect((await store.readDocument(DocumentId('doc-1')))!.revision, Revision(1));
    });

    test('returns the recorded result for an exact idempotent replay', () async {
      final store = InMemoryPersistenceStore();
      final first = await store.commit(request());
      final replay = await store.commit(request());

      expect(first.status, PersistenceCommitStatus.committed);
      expect(replay.status, PersistenceCommitStatus.committed);
      expect(replay.record, same(first.record));
      expect((await store.readDocument(DocumentId('doc-1')))!.revision, Revision(1));
    });

    test('fails closed when OperationId is reused with a different digest', () async {
      final store = InMemoryPersistenceStore();
      await store.commit(request());
      final conflict = await store.commit(
        request(digest: 'different-digest'),
      );

      expect(conflict.status, PersistenceCommitStatus.notCommitted);
      expect(conflict.reason, contains('OperationId reuse conflicts'));
      expect((await store.readDocument(DocumentId('doc-1')))!.revision, Revision(1));
    });

    test('fails closed when OperationId is reused for another document', () async {
      final store = InMemoryPersistenceStore();
      await store.commit(request());
      final conflict = await store.commit(request(document: 'doc-2'));

      expect(conflict.status, PersistenceCommitStatus.notCommitted);
      expect(await store.readDocument(DocumentId('doc-2')), isNull);
    });

    test('replays by the approved identity tuple while digest computation is deferred',
        () async {
      final store = InMemoryPersistenceStore();
      final first = await store.commit(request());
      final replay = await store.commit(
        request(bytes: const [90, 91, 92]),
      );

      expect(first.status, PersistenceCommitStatus.committed);
      expect(replay.status, PersistenceCommitStatus.committed);
      expect(replay.record, same(first.record));
      // The store does not claim that CandidateDigest was computed from these bytes.
      expect((await store.readDocument(DocumentId('doc-1')))!.acceptedStateBytes,
          [10, 20, 30]);
    });

    test('reports an interruption before linearization as indeterminate then not committed',
        () async {
      final store = InMemoryPersistenceStore(
        faultMode: InMemoryCommitFaultMode.beforeLinearization,
      );
      final attempt = await store.commit(request());

      expect(attempt.status, PersistenceCommitStatus.commitIndeterminate);
      final recovered = await store.getOperation(OperationId('op-1'));
      expect(recovered.status, PersistenceCommitStatus.notCommitted);
      expect(await store.readDocument(DocumentId('doc-1')), isNull);
    });

    test('reports an interruption after linearization as indeterminate then committed',
        () async {
      final store = InMemoryPersistenceStore(
        faultMode: InMemoryCommitFaultMode.afterLinearizationBeforeAcknowledgement,
      );
      final attempt = await store.commit(request());

      expect(attempt.status, PersistenceCommitStatus.commitIndeterminate);
      final recovered = await store.getOperation(OperationId('op-1'));
      expect(recovered.status, PersistenceCommitStatus.committed);
      expect(recovered.record!.revision, Revision(1));
      expect(recovered.record!.operationId, OperationId('op-1'));
      expect(recovered.record!.candidateDigest, CandidateDigest('digest-1'));
    });

    test('supports multiple sequential revisions', () async {
      final store = InMemoryPersistenceStore();
      expect((await store.commit(request())).record!.revision, Revision(1));
      expect(
        (await store.commit(
          request(baseRevision: 1, operation: 'op-2', bytes: const [40]),
        )).record!.revision,
        Revision(2),
      );
    });

    test('exposes the implementation through the PersistenceStore interface', () {
      final PersistenceStore store = InMemoryPersistenceStore();
      expect(store, isA<PersistenceStore>());
    });
  });
}
