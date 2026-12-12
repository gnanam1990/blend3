#![allow(dead_code)]
mod attacks;
mod board;
mod eval;
mod types;
mod zobrist;

use std::cell::RefCell;
use board::Board;
use eval::{evaluator, extract_72_features_cached, PawnCache};
use types::Color;

thread_local! {
    static STATE: RefCell<(Board, PawnCache)> = RefCell::new((Board::empty(), PawnCache::new()));
}

/// The engine supplies 12 bitboards in white/black and pawn-to-king order.
/// Position feature extraction uses occupancy, piece sets, side and pawn key.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn julia984_score(pieces: *const [[u64; 6]; 2], side: u32, pawn_key: u64) -> i32 {
    let pieces = unsafe { &*pieces };
    STATE.with_borrow_mut(|(board, cache)| {
        board.pieces = *pieces;
        board.side = if side == 0 { Color::White } else { Color::Black };
        board.occ = pieces.map(|side| side.into_iter().fold(0, |occ, bb| occ | bb));
        board.all_occ = board.occ[0] | board.occ[1];
        board.pawn_hash = pawn_key;
        let (features, phase) = extract_72_features_cached(board, cache);
        evaluator().eval_from_features(&features, phase)
    })
}

#[cfg(test)]
mod bridge_tests {
    use super::*;
    #[test]
    fn bridge_matches_full_board() {
        for fen in [
            board::STARTPOS_FEN,
            "r1bqk2r/2ppbppp/p1n5/1p6/B3P3/4Q3/PPP2PPP/RNB2RK1 b KQkq - 0 1",
            "8/8/1k6/p2p1p2/P2P1P2/2K5/8/8 w - - 0 1",
        ] {
            let board = Board::from_fen(fen).unwrap();
            let expected = evaluator().evaluate(&board);
            assert_eq!(unsafe { julia984_score(&board.pieces, board.side as u32, board.pawn_hash) }, expected);
        }
    }
}
