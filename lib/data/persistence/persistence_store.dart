import '../../core/admission/value_objects.dart';
import '../../core/persistence/persistence_commit_contract.dart';

/// Storage boundary for accepted document states.
///
/// Implementations must make the commit record and document revision
/// observable atomically at their linearization point. Operation lookup is
/// intentionally keyed by OperationId alone.
abstract interface class PersistenceStore {
  Future<PersistenceCommitResult> commit(PersistenceCommitRequest request);

  /// Returns COMMITTED or NOT_COMMITTED when known. Implementations may return
  /// COMMIT_INDETERMINATE when the durable outcome cannot yet be established.
  Future<PersistenceCommitResult> getOperation(OperationId operationId);

  Future<PersistedDocument?> readDocument(DocumentId documentId);
}
