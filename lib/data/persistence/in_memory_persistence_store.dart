import '../../core/admission/document_core_admission.dart';
import '../../core/admission/value_objects.dart';
import '../../core/persistence/persistence_commit_contract.dart';
import 'persistence_store.dart';

/// One-shot fault points used only to exercise uncertain commit outcomes.
enum InMemoryCommitFaultMode {
  none,
  beforeLinearization,
  afterLinearizationBeforeAcknowledgement,
}

/// Reference implementation of [PersistenceStore] for contract tests only.
///
/// This store is process-memory-only. It is not a disk store, does not survive
/// process termination, and does not establish production persistence
/// conformance, crash durability, or filesystem/database atomicity.
class InMemoryPersistenceStore implements PersistenceStore {
  InMemoryPersistenceStore({
    DocumentCoreAdmission? admission,
    this.faultMode = InMemoryCommitFaultMode.none,
  }) : _admission = admission ?? DocumentCoreAdmission();

  final DocumentCoreAdmission _admission;
  InMemoryCommitFaultMode faultMode;

  final Map<OperationId, PersistenceCommitRecord> _operations = {};
  final Map<DocumentId, PersistedDocument> _documents = {};

  @override
  Future<PersistenceCommitResult> commit(PersistenceCommitRequest request) {
    // Admission is verified before any mutation of either in-memory index.
    final verification = _admission.verifyForCommit(
      receipt: request.admissionReceipt,
      documentId: request.documentId,
      expectedBaseRevision: request.expectedBaseRevision,
      operationId: request.operationId,
      candidateDigest: request.candidateDigest,
    );
    if (!verification.accepted) {
      return Future.value(
        PersistenceCommitResult.notCommitted(
          verification.reason ?? 'Admission receipt verification failed.',
        ),
      );
    }

    final previous = _operations[request.operationId];
    if (previous != null) {
      if (PersistenceCommitContract.sameOperation(request, previous)) {
        return Future.value(PersistenceCommitResult.committed(previous));
      }
      return Future.value(
        const PersistenceCommitResult.notCommitted(
          'OperationId reuse conflicts with its originally recorded identity.',
        ),
      );
    }

    final current = _documents[request.documentId];
    final currentRevision =
        current?.revision ?? PersistenceCommitContract.initialRevision;
    if (request.expectedBaseRevision != currentRevision) {
      return Future.value(
        PersistenceCommitResult.notCommitted(
          'Revision conflict: expected ${request.expectedBaseRevision.value}, '
          'current ${currentRevision.value}.',
        ),
      );
    }

    if (faultMode == InMemoryCommitFaultMode.beforeLinearization) {
      faultMode = InMemoryCommitFaultMode.none;
      return Future.value(
        const PersistenceCommitResult.indeterminate(
          'Simulated interruption before the linearization point.',
        ),
      );
    }

    final record = PersistenceCommitRecord(
      documentId: request.documentId,
      revision: Revision(currentRevision.value + 1),
      operationId: request.operationId,
      candidateDigest: request.candidateDigest,
      acceptedStateBytes: request.acceptedStateBytes,
    );

    // In-memory linearization point: publish operation and document state
    // synchronously, without yielding between the two index updates.
    _operations[request.operationId] = record;
    _documents[request.documentId] = PersistedDocument(
      documentId: request.documentId,
      revision: record.revision,
      acceptedStateBytes: record.acceptedStateBytes,
    );

    if (faultMode ==
        InMemoryCommitFaultMode.afterLinearizationBeforeAcknowledgement) {
      faultMode = InMemoryCommitFaultMode.none;
      return Future.value(
        const PersistenceCommitResult.indeterminate(
          'Simulated interruption after linearization and before acknowledgement.',
        ),
      );
    }

    return Future.value(PersistenceCommitResult.committed(record));
  }

  @override
  Future<PersistenceCommitResult> getOperation(OperationId operationId) {
    final record = _operations[operationId];
    if (record == null) {
      return Future.value(
        const PersistenceCommitResult.notCommitted(
          'No committed operation with this OperationId is present.',
        ),
      );
    }
    return Future.value(PersistenceCommitResult.committed(record));
  }

  @override
  Future<PersistedDocument?> readDocument(DocumentId documentId) {
    return Future.value(_documents[documentId]);
  }
}
