import '../admission/document_core_admission.dart';
import '../admission/value_objects.dart';

/// Outcome of a persistence operation. An indeterminate result must be
/// reconciled with [PersistenceStore.getOperation], never blindly retried.
enum PersistenceCommitStatus {
  committed,
  notCommitted,
  commitIndeterminate,
}

/// The observable identity of a linearized commit.
class PersistenceCommitRecord {
  PersistenceCommitRecord({
    required this.documentId,
    required this.revision,
    required this.operationId,
    required this.candidateDigest,
    required List<int> acceptedStateBytes,
  }) : acceptedStateBytes = List<int>.unmodifiable(acceptedStateBytes);

  final DocumentId documentId;
  final Revision revision;
  final OperationId operationId;
  final CandidateDigest candidateDigest;

  /// Opaque caller-provided bytes. This contract does not canonicalize them,
  /// calculate CandidateDigest, or prove that the digest represents these bytes.
  final List<int> acceptedStateBytes;
}

/// Immutable request to commit a state already accepted by Document Core.
class PersistenceCommitRequest {
  PersistenceCommitRequest({
    required this.admissionReceipt,
    required this.documentId,
    required this.expectedBaseRevision,
    required this.operationId,
    required this.candidateDigest,
    required List<int> acceptedStateBytes,
  }) : acceptedStateBytes = List<int>.unmodifiable(acceptedStateBytes);

  final AdmissionReceipt admissionReceipt;
  final DocumentId documentId;
  final Revision expectedBaseRevision;
  final OperationId operationId;
  final CandidateDigest candidateDigest;

  /// Opaque bytes supplied by the caller; serialization is outside this slice.
  final List<int> acceptedStateBytes;
}

/// Immutable view of the latest committed state of a document.
class PersistedDocument {
  PersistedDocument({
    required this.documentId,
    required this.revision,
    required List<int> acceptedStateBytes,
  }) : acceptedStateBytes = List<int>.unmodifiable(acceptedStateBytes);

  final DocumentId documentId;
  final Revision revision;
  final List<int> acceptedStateBytes;
}

/// Result of a commit attempt or operation-status lookup.
class PersistenceCommitResult {
  const PersistenceCommitResult._({
    required this.status,
    this.record,
    this.reason,
  });

  const PersistenceCommitResult.committed(PersistenceCommitRecord record)
      : this._(status: PersistenceCommitStatus.committed, record: record);

  const PersistenceCommitResult.notCommitted(String reason)
      : this._(status: PersistenceCommitStatus.notCommitted, reason: reason);

  const PersistenceCommitResult.indeterminate([String? reason])
      : this._(
          status: PersistenceCommitStatus.commitIndeterminate,
          reason: reason,
        );

  final PersistenceCommitStatus status;
  final PersistenceCommitRecord? record;
  final String? reason;
}

/// Shared contract constants and identity rules for P-L1-01a.
abstract final class PersistenceCommitContract {
  /// A new document has virtual revision zero before its first commit.
  /// Its first successful commit therefore produces revision one.
  static final Revision initialRevision = Revision(0);

  /// OperationId is globally unique within a store. A replay is equivalent
  /// only when documentId, expectedBaseRevision, candidateDigest, and the
  /// exact opaque state bytes all match the original request.
  ///
  /// CandidateDigest calculation and canonical serialization are deferred;
  /// matching a supplied digest is not proof of content integrity.
  static bool sameOperation(
    PersistenceCommitRequest request,
    PersistenceCommitRecord record,
  ) {
    return request.documentId == record.documentId &&
        request.expectedBaseRevision.value == record.revision.value - 1 &&
        request.candidateDigest == record.candidateDigest &&
        _sameBytes(request.acceptedStateBytes, record.acceptedStateBytes);
  }

  static bool _sameBytes(List<int> left, List<int> right) {
    if (left.length != right.length) return false;
    for (var index = 0; index < left.length; index++) {
      if (left[index] != right[index]) return false;
    }
    return true;
  }
}
