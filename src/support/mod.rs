pub mod atomic_file;
mod clock;
pub mod countdown;
mod fs;
pub mod maintenance_gate;
pub mod redact;

pub use atomic_file::{replace_atomically_with, FileMutator, StdFileMutator};
pub use clock::{Clock, SystemClock};
pub use fs::{FileSystem, RealFileSystem};
pub use maintenance_gate::{ExclusiveMaintenanceGuard, MaintenanceGate, SharedMaintenanceGate};

#[cfg(test)]
pub use atomic_file::{AtomicFailPoint, FailingMutator};
#[cfg(test)]
pub use clock::FixedClock;
