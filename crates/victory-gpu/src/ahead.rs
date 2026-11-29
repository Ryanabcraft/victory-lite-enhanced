//! Buffers of 64 KiB made ahead of the title's need for them.
//!
//! Making such a pair (one the CPU maps, one in the card's memory) takes
//! about 0.8 ms, and a scene's first frame asks for thousands. A low-priority
//! thread makes them while the title shows its logos and keeps some in store
//! afterwards (`VICTORY_BUFFERS_AHEAD=<n>`: that many first, at most 1,024
//! kept afterwards; 512 by default here, 0: none, as before). A buffer taken
//! from here is what `shared_buffer` or `uav_buffer` would have made then.

use std::sync::Mutex;
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};

use windows::Win32::Graphics::Direct3D12::ID3D12Resource;

/// The size of the buffers made ahead.
pub(crate) const SIZE: u64 = 1 << 16;
/// Kept in store once the first lot is made.
const KEPT: usize = 1024;

struct Shared(ID3D12Resource, usize);
// SAFETY: D3D12 objects are free-threaded; the address is of its own mapping.
unsafe impl Send for Shared {}

struct Card(ID3D12Resource);
// SAFETY: D3D12 objects are free-threaded.
unsafe impl Send for Card {}

static SHARED: Mutex<Vec<Shared>> = Mutex::new(Vec::new());
static CARD: Mutex<Vec<Card>> = Mutex::new(Vec::new());
/// Whether the title's buffers get a side in the card's memory, so they are
/// made ahead from then on.
static CARD_WANTED: AtomicBool = AtomicBool::new(false);
/// Taken from the store: buffers the CPU maps, buffers on the card.
static TAKEN: [AtomicUsize; 2] = [AtomicUsize::new(0), AtomicUsize::new(0)];

fn first() -> usize {
    static N: std::sync::OnceLock<usize> = std::sync::OnceLock::new();
    *N.get_or_init(|| first_from(std::env::var("VICTORY_BUFFERS_AHEAD").ok()))
}

fn first_from(asked: Option<String>) -> usize {
    // 512, not the upstream 4096: these are L0 buffers, and 8 GB of card
    // memory leaves little room for a larger store.
    let n = asked.and_then(|v| v.trim().parse::<usize>().ok()).unwrap_or(512);
    n.min(16_384)
}

/// Starts the thread that makes the buffers, once, from the first title
/// buffer that gets a copy in the card's memory.
pub(crate) fn start() {
    if first() == 0 {
        return;
    }
    static STARTED: std::sync::Once = std::sync::Once::new();
    STARTED.call_once(|| {
        if std::thread::Builder::new().name("victory-ahead".into()).spawn(fill).is_err() {
            tracing::warn!("no thread for the buffers made ahead: each is made when it is asked for");
        }
    });
}

/// Says that the title's buffers get a side in the card's memory, and starts
/// making them ahead. Called when the first such copy is made, not by the
/// tools (`victory warm` starts a process for every 40 pipelines).
pub(crate) fn want_card() {
    CARD_WANTED.store(true, Ordering::Relaxed);
    start();
}

/// A buffer of [`SIZE`] the CPU maps, if one is in store.
pub(crate) fn shared() -> Option<(ID3D12Resource, *mut u8)> {
    if first() == 0 {
        return None;
    }
    let made = SHARED.lock().unwrap_or_else(|e| e.into_inner()).pop()?;
    TAKEN[0].fetch_add(1, Ordering::Relaxed);
    Some((made.0, made.1 as *mut u8))
}

/// A buffer of [`SIZE`] in the card's memory, if one is in store. Never
/// starts the thread, so tools do not fill the store.
pub(crate) fn card_if_ready() -> Option<ID3D12Resource> {
    if first() == 0 || !CARD_WANTED.load(Ordering::Relaxed) {
        return None;
    }
    let made = CARD.lock().unwrap_or_else(|e| e.into_inner()).pop()?;
    TAKEN[1].fetch_add(1, Ordering::Relaxed);
    Some(made.0)
}

fn fill() {
    #[cfg(windows)]
    {
        use windows::Win32::System::Threading::{GetCurrentThread, SetThreadPriority, THREAD_PRIORITY_BELOW_NORMAL};
        // SAFETY: a plain call on our own thread.
        unsafe {
            let _ = SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_BELOW_NORMAL);
        }
    }
    // (The first buffer may be asked for while the host is still being set up.)
    let mut waited = 0;
    let host = loop {
        if let Some(host) = crate::host::host() {
            break host;
        }
        waited += 1;
        if waited > 1200 {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(50));
    };
    let began = std::time::Instant::now();
    let mut want = first();
    let mut said = false;
    loop {
        let shared = SHARED.lock().unwrap_or_else(|e| e.into_inner()).len();
        let card = CARD.lock().unwrap_or_else(|e| e.into_inner()).len();
        // A store on the card must not take what textures need (seven tenths
        // of the budget; the title's own copies stop at eight).
        let card_room = CARD_WANTED.load(Ordering::Relaxed)
            && host.video_memory().is_none_or(|[budget, used, ..]| used + SIZE <= budget / 100 * 70);
        let pressure = crate::residency::pressured() || crate::residency::critical_commit();
        let more_shared = shared < want && !pressure;
        let more_card = card < want && card_room && !pressure;
        if !more_shared && !more_card {
            if !said && shared >= want && (card >= want || !card_room) {
                said = true;
                tracing::info!(
                    "buffers of 64 KiB made ahead (VICTORY_BUFFERS_AHEAD={}): {} the CPU maps, {} on the card, in store {:.1} s; \
                     taken meanwhile {} and {}; from now on {} kept",
                    first(),
                    shared,
                    card,
                    began.elapsed().as_secs_f64(),
                    TAKEN[0].load(Ordering::Relaxed),
                    TAKEN[1].load(Ordering::Relaxed),
                    first().min(KEPT)
                );
                want = first().min(KEPT);
            }
            std::thread::sleep(std::time::Duration::from_millis(if said { 20 } else { 50 }));
            continue;
        }
        // Under memory pressure the store fills no further; what is there
        // keeps being served (`more_shared` and `more_card` were false above).
        if more_shared && let Some((buffer, data)) = host.shared_buffer_now(SIZE) {
            SHARED.lock().unwrap_or_else(|e| e.into_inner()).push(Shared(buffer, data as usize));
        }
        if more_card && let Some(buffer) = host.uav_buffer_now(SIZE) {
            CARD.lock().unwrap_or_else(|e| e.into_inner()).push(Card(buffer));
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_default_store_is_small_and_the_switch_is_capped() {
        assert_eq!(first_from(None), 512);
        assert_eq!(first_from(Some("4096".into())), 4096);
        assert_eq!(first_from(Some("x".into())), 512);
        assert_eq!(first_from(Some("99999".into())), 16_384);
    }
}
