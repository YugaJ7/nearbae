/// Why someone is reported (contract `ReportReason`, ADR 0036).
enum ReportReason {
  harassment,
  unsafeBehaviour,
  noShow,
  paymentIssue,
  fakeProfile,
  underage,
  spam,
  other,
}

/// Longest free text a report accepts.
const int reportDetailsMaxLength = 1000;
