{
  # Distrust the root that signed the compromised eMudhra intermediates
  # (Mozilla advisory, 2026-10-20). The emSign roots from the same advisory are
  # gone from the NSS bundle as of cacert 3.131.1, and naming an absent cert
  # fails the cacert build, so only the root still shipped stays listed (WA-040).
  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
  ];
}
