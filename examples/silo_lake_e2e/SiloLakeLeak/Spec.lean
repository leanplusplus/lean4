import SiloLakeE2E.Kernels

namespace SiloLakeLeak

set_option compiler.ignoreBorrowAnnotation true in
/-- `@[extern, secret]` binding to `silo_fe_same_leak` — emitted into `Spec.c.secret.json` and audited post-link by Lake! -/
@[extern "silo_fe_same_leak", secret]
opaque feSameLeak (a b : @& SiloLakeE2E.Fe) : @pub UInt64

end SiloLakeLeak
